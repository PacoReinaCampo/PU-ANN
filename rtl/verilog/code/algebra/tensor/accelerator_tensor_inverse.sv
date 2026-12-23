////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _               //
//                                           / _(_)    | |   | |              //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              //
//                  | |                                                       //
//                  |_|                                                       //
//                                                                            //
//                                                                            //
//              Peripheral-NTM for MPSoC                                      //
//              Neural Turing Machine for MPSoC                               //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2020-2021 by the author(s)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//
////////////////////////////////////////////////////////////////////////////////
// Author(s):
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>

// Sequence the input and result transfers for tensor inverse.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_tensor_inverse #(
  // Sample and dimension widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // Rising-edge clock and active-low reset.
  input wire CLK,
  input wire RST,

  // START and READY frame the operation. Enable signals coordinate individual transfers.
  input  wire  START,
  output logic READY,
  input  wire  DATA_IN_I_ENABLE,
  input  wire  DATA_IN_J_ENABLE,
  input  wire  DATA_IN_K_ENABLE,
  output logic DATA_I_ENABLE,
  output logic DATA_J_ENABLE,
  output logic DATA_K_ENABLE,
  output logic DATA_OUT_I_ENABLE,
  output logic DATA_OUT_J_ENABLE,
  output logic DATA_OUT_K_ENABLE,

  // Dimension limits and data words for the active streams.
  input  wire  [CONTROL_SIZE-1:0] SIZE_I_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_J_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_K_IN,
  input  wire  [   DATA_SIZE-1:0] DATA_IN,
  output logic [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Gauss-Jordan elimination with partial pivoting on the last two axes.
  // Return zeros for a singular slice. Empty or non-square inputs finish without data.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [3:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_IDENTITY,
    STATE_START_PIVOT,
    STATE_FIND_PIVOT,
    STATE_EXCHANGE,
    STATE_PIVOT,
    STATE_NORMALIZE,
    STATE_ELIMINATE_LOAD,
    STATE_ELIMINATE_SUBTRACT,
    STATE_ELIMINATE_NEXT,
    STATE_NEXT_COLUMN,
    STATE_OUTPUT,
    STATE_NEXT_SLICE
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [                $clog2(MAX_DIM+1)-1:0] len_i;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_j;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_k;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_h;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_i;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_j;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_k;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_p;
  logic            [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_data;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_data_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_data_2;

  // Pivot and elimination factor for the current column.
  ann_word_t pivot_value;
  ann_word_t factor;
  // Record a missing pivot during matrix inversion.
  logic      singular;
  // Working matrix and inverse during elimination.
  ann_word_t data_buf    [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word_t inv_buf     [0:MAX_DIM*MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state             <= STATE_STARTER;
      READY             <= 1'b0;
      DATA_I_ENABLE     <= 1'b0;
      DATA_J_ENABLE     <= 1'b0;
      DATA_K_ENABLE     <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;
      DATA_OUT          <= ZERO_DATA;
      idx_h             <= 0;
      idx_i             <= 0;
      idx_j             <= 0;
      idx_k             <= 0;
      idx_p             <= 0;
      singular          <= 1'b0;
      len_i             <= 0;
      len_j             <= 0;
      len_k             <= 0;
      count_data        <= 0;
      pos_data_1        <= 0;
      pos_data_2        <= 0;
    end else begin
      READY             <= 1'b0;
      DATA_I_ENABLE     <= 1'b0;
      DATA_J_ENABLE     <= 1'b0;
      DATA_K_ENABLE     <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_i <= SIZE_I_IN;
            len_j <= SIZE_J_IN;
            len_k <= SIZE_K_IN;
            idx_h <= 0;
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            idx_p <= 0;
            if (SIZE_I_IN == 0 || SIZE_J_IN == 0 || SIZE_K_IN == 0 || SIZE_J_IN != SIZE_K_IN) begin
              READY <= 1'b1;
            end else begin
              count_data    <= 0;
              pos_data_1    <= 0;
              pos_data_2    <= 0;
              DATA_I_ENABLE <= 1'b1;
              DATA_J_ENABLE <= 1'b1;
              DATA_K_ENABLE <= 1'b1;
              state         <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_data < len_i * len_j * len_k && DATA_IN_K_ENABLE == 1'b1 &&
              (DATA_IN_I_ENABLE == 1'b1 || pos_data_1 != 0 || pos_data_2 != 0) &&
              (DATA_IN_J_ENABLE == 1'b1 || pos_data_2 != 0)) begin
            data_buf[count_data] <= DATA_IN;
            count_data           <= count_data + 1;
            if (count_data + 1 < len_i * len_j * len_k) begin
              if (pos_data_1 + 1 == len_j && pos_data_2 + 1 == len_k) begin
                DATA_I_ENABLE <= 1'b1;
              end
              if (pos_data_2 + 1 == len_k) begin
                DATA_J_ENABLE <= 1'b1;
              end
              DATA_K_ENABLE <= 1'b1;
            end
            if (pos_data_2 + 1 == len_k) begin
              pos_data_2 <= 0;
              if (pos_data_1 + 1 == len_j) begin
                pos_data_1 <= 0;
              end else begin
                pos_data_1 <= pos_data_1 + 1;
              end
            end else begin
              pos_data_2 <= pos_data_2 + 1;
            end
          end
          if (count_data == len_i * len_j * len_k) begin
            state <= STATE_IDENTITY;
          end
        end

        STATE_IDENTITY: begin
          if (idx_j == idx_k) begin
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))] <= ONE_DATA;
          end else begin
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))] <= ZERO_DATA;
          end
          singular <= 1'b0;
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            if (idx_j + 1 == len_k) begin
              idx_j <= 0;
              state <= STATE_START_PIVOT;
            end else begin
              idx_j <= idx_j + 1;
            end
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_START_PIVOT: begin
          idx_p <= idx_h;
          state <= STATE_FIND_PIVOT;
        end

        STATE_FIND_PIVOT: begin
          // Select the largest absolute pivot in the remaining rows.
          if (data_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_h))][62:0] >
              data_buf[((int'(idx_i)*int'(len_j)+int'(idx_p))*int'(len_k)+int'(idx_h))][62:0] && idx_j >= idx_h) begin
            idx_p <= idx_j;
          end
          if (idx_j + 1 == len_k) begin
            idx_j <= 0;
            state <= STATE_EXCHANGE;
          end else begin
            idx_j <= idx_j + 1;
          end
        end

        STATE_EXCHANGE: begin
          if (idx_p != idx_h) begin
            data_buf[((int'(idx_i)*int'(len_j)+int'(idx_p))*int'(len_k)+int'(idx_k))] <=
              data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))];
            data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))] <=
              data_buf[((int'(idx_i)*int'(len_j)+int'(idx_p))*int'(len_k)+int'(idx_k))];
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_p))*int'(len_k)+int'(idx_k))] <=
              inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))];
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))] <=
              inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_p))*int'(len_k)+int'(idx_k))];
          end
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= STATE_PIVOT;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_PIVOT: begin
          pivot_value <= data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_h))];
          if (data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_h))] == ZERO_DATA) begin
            singular <= 1'b1;
          end
          state <= STATE_NORMALIZE;
        end

        STATE_NORMALIZE: begin
          data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))] <= fp_div(
            data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))], pivot_value
          );
          inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))] <= fp_div(
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))], pivot_value
          );
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= STATE_ELIMINATE_LOAD;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_ELIMINATE_LOAD: begin
          factor <= data_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_h))];
          state  <= STATE_ELIMINATE_SUBTRACT;
        end

        STATE_ELIMINATE_SUBTRACT: begin
          if (idx_j != idx_h) begin
            data_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))] <= fp_sub(
              data_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))],
              fp_mul(
                factor, data_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))])
            );
            inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))] <= fp_sub(
              inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))],
              fp_mul(
                factor, inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_h))*int'(len_k)+int'(idx_k))])
            );
          end
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= STATE_ELIMINATE_NEXT;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_ELIMINATE_NEXT: begin
          if (idx_j + 1 == len_k) begin
            idx_j <= 0;
            state <= STATE_NEXT_COLUMN;
          end else begin
            idx_j <= idx_j + 1;
            state <= STATE_ELIMINATE_LOAD;
          end
        end

        STATE_NEXT_COLUMN: begin
          if (idx_h + 1 == len_k) begin
            idx_h <= 0;
            state <= STATE_OUTPUT;
          end else begin
            idx_h <= idx_h + 1;
            state <= STATE_START_PIVOT;
          end
        end

        STATE_OUTPUT: begin
          if (singular == 1'b1) begin
            DATA_OUT <= ZERO_DATA;
          end else begin
            DATA_OUT <= inv_buf[((int'(idx_i)*int'(len_j)+int'(idx_j))*int'(len_k)+int'(idx_k))];
          end
          if (idx_j == 0 && idx_k == 0) begin
            DATA_OUT_I_ENABLE <= 1'b1;
          end
          if (idx_k == 0) begin
            DATA_OUT_J_ENABLE <= 1'b1;
          end
          DATA_OUT_K_ENABLE <= 1'b1;
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            if (idx_j + 1 == len_k) begin
              idx_j <= 0;
              state <= STATE_NEXT_SLICE;
            end else begin
              idx_j <= idx_j + 1;
            end
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_NEXT_SLICE: begin
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= STATE_STARTER;
            READY <= 1'b1;
          end else begin
            idx_i <= idx_i + 1;
            state <= STATE_IDENTITY;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_tensor_inverse

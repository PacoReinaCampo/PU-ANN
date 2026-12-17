package ann_accelerator_classes_pkg;
  import ann_accelerator_vectors::*;

  class ann_driver;
    virtual ann_accelerator_if vif;

    function new(virtual ann_accelerator_if vif);
      this.vif = vif;
    endfunction

    task drive(vector_t v);
      vif.present(v);
    endtask
  endclass

  class ann_monitor;
    virtual ann_accelerator_if vif;

    function new(virtual ann_accelerator_if vif);
      this.vif = vif;
    endfunction

    function sample_t observe(vector_t v);
      if (vif.ready !== 1 || vif.start !== 0)
        $fatal(1, "Sample outside completion");
      if ({vif.op, vif.a, vif.b} !== {v.op, v.a, v.b})
        $fatal(1, "Request changed before completion");
      return vif.sampled;
    endfunction
  endclass

  class ann_scoreboard;
    int checked = 0;

    function void compare(vector_t v, sample_t actual, int tolerance);
      check_sample(checked, v, actual, tolerance);
      checked++;
    endfunction
  endclass
endpackage

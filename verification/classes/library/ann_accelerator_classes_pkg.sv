// Provide transaction-level driving, monitoring and independent comparison.
package ann_accelerator_classes_pkg;
  import ann_accelerator_vectors_pkg::*;

  // Translate test transactions into interface activity.
  class ann_driver;
    // Shared interface for driving requests and sampling responses.
    virtual ann_accelerator_if vif;

    function new(  /* Interface handle. */ virtual ann_accelerator_if vif);
      this.vif = vif;
    endfunction

    // Apply the requested transaction to the interface.
    task drive(  /* Input vector. */ vector_t v);
      vif.present(v);
    endtask
  endclass

  // Capture responses independently of stimulus generation.
  class ann_monitor;
    // Shared interface for driving requests and sampling responses.
    virtual ann_accelerator_if vif;

    function new(  /* Interface handle. */ virtual ann_accelerator_if vif);
      this.vif = vif;
    endfunction

    // Check the sampled response against the expected vector.
    function sample_t observe(  /* Input vector. */ vector_t v);
      if (vif.ready !== 1 || vif.start !== 0) $fatal(1, "Sample outside completion");
      if ({vif.op, vif.a, vif.b} !== {v.op, v.a, v.b}) $fatal(1, "Request changed before completion");
      return vif.sampled;
    endfunction
  endclass

  // Compare observed responses with the expected data and flags.
  class ann_scoreboard;
    // Count completed scoreboard comparisons.
    int checked = 0;

    function void compare(input vector_t v,  // Expected transaction and status.
                          input sample_t actual,  // Response captured from the design.
                          input int tolerance);
      // Count completed scoreboard comparisons.
      check_sample(checked, v, actual, tolerance);
      checked++;
    endfunction
  endclass
endpackage

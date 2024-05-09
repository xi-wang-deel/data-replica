include: "/looker/views/dbt_payroll/payroll/base/fact_g2n_generation.view.lkml"
view: +fact_g2n_generation {

#########################
#---CUSTOM DIMENSIONS---#
#########################


#########################
#---CUSTOM MEASURES---#
#########################


  measure: count_g2n_generation_completed {
    label: "# g2n generation completed"
    type: count
    value_format_name: decimal_0
    description: "Count of all Deel G2N generation attempts that were completed, which means that the Deel G2N report was generated successfully"
    filters: [g2n_generation_status: "COMPLETED"]
    drill_fields: [detail*]
  }

  measure: count_g2n_generation_failed {
    label: "# g2n generation failed"
    type: count
    value_format_name: decimal_0
    description: "Count of all Deel G2N generation attempts that were failed, which means that the Deel G2N report was NOT generated successfully"
    filters: [g2n_generation_status: "FAILED"]
    drill_fields: [detail*]
  }

  measure: count_cycle {
    label: "# cycles"
    description: "Number of cycles with a Deel G2N attempt generation"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_event_id} ;;
    drill_fields: [detail*]

  }


}

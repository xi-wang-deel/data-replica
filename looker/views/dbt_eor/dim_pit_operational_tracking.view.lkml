#view: dim_pit_operational_tracking {
#    sql_table_name:dbt_eor.dim_pit_operational_tracking
#      ;;
#
#    dimension: row_id {
#      type: number
#      primary_key: yes
#      hidden:  yes
#      sql: ${TABLE}.row_id ;;
#    }
#
#    dimension: month {
#      type: string
#      sql: ${TABLE}.month ;;
#    }
#
#    dimension: cycle {
#      type: string
#      sql: ${TABLE}.cycle ;;
#    }
#
#    dimension: cycle_name {
#      type: string
#      sql: ${TABLE}.cycle_name ;;
#    }
#
#    dimension: tab {
#      type: string
#      sql: ${TABLE}.tab ;;
#    }
#
#    dimension: country {
#      type: string
#      sql: ${TABLE}.country ;;
#    }
#
#  dimension: core_ops_owner {
#    type: string
#    sql: ${TABLE}.core_ops_owner ;;
#  }
#
#    dimension: eor_id {
#      type: number
#      sql: ${TABLE}.eor_id ;;
#    }
#
#    dimension: payroll_report_sent {
#      type: number
#      sql: ${TABLE}.payroll_report_sent_ ;;
#    }
#
#    dimension: payroll_report_received {
#      type: number
#      sql: ${TABLE}.payroll_report_received ;;
#    }
#
#    dimension: invoices_qad {
#      type: number
#      sql: ${TABLE}.invoices_qa_d  ;;
#    }
#
#    dimension: payment_qa {
#      type: number
#      sql: ${TABLE}.payment_qa ;;
#    }
#
#    dimension: payslips_published {
#      type: number
#      sql: ${TABLE}.payslips_published ;;
#    }
#
#  dimension: entity_score_per_cycle {
#    type: number
#    value_format: "0.00%"
#    sql: ${TABLE}.entity_score_per_cycle ;;
#  }
#
#    ##########. CUSTOM DIMENSIONS.  ###########
#
#    ##########. MEASURES.  ###########
#
#    measure: count {
#      type: count
#      #drill_fields: []
#    }
#  }

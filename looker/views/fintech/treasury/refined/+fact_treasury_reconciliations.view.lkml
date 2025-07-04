include: "../base/fact_treasury_reconciliations.view.lkml"

view: +fact_treasury_reconciliations {

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "Dynamic time frame to change between date, week, month and quarter"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        reconciliation_id,
        created_time,
        type,
        explanation,
        is_reconciled
    ]
  }
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: created_dynamic_timeframe {
    type: string
    sql:
      CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
      END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }
  measure: count_reconciled {
    type: count_distinct
    value_format_name: decimal_0
    sql: iff(${is_reconciled} = true,  ${reconciliation_id}, null) ;;
    drill_fields: [detail*]
  }
  measure: count_not_reconciled {
    type: count_distinct
    value_format_name: decimal_0
    sql: iff(${is_reconciled} = false,  ${reconciliation_id}, null);;
    drill_fields: [detail*]
  }
  measure: pct_reconciled {
    type: number
    value_format_name: percent_2
    sql: DIV0(${count_reconciled}, ${count}) ;;
    drill_fields: [detail*]
  }
  measure: pct_not_reconciled {
    type: number
    value_format_name: percent_2
    sql: DIV0(${count_not_reconciled}, ${count}) ;;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}

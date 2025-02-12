include: "../base/fintech_child_invoices.view.lkml"
view: +fintech_child_invoices {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-08-05
## Updated date: 2024-08-05


##################
#---PARAMETERS---#
##################

#{

  parameter: is_amount_consistent_filter {
    description: "Filter parameter to be used with is_amount_consistent_parameter"
    type: string
    allowed_value: { value: "Is amount consistent (LC and USD)" }
    allowed_value: { value: "Is amount consistent (LC or USD)" }
    allowed_value: { value: "Is amount consistent LC" }
    allowed_value: { value: "Is amount consistent USD" }
    default_value: "Is amount consistent (LC AND USD)"
  }

  dimension: is_amount_consistent_parameter {
    type: yesno
    group_label: " Boolean"
    description: "Invoice amount selection"
    sql:
    CASE
      WHEN {% parameter is_amount_consistent_filter %} = 'Is amount consistent (LC and USD)' THEN ${is_amount_consistent}
      WHEN {% parameter is_amount_consistent_filter %} = 'Is amount consistent (LC or USD)' THEN ${is_amount_consistent_lc_or_usd}
      WHEN {% parameter is_amount_consistent_filter %} = 'Is amount consistent LC' THEN ${is_amount_lc_consistent}
      WHEN {% parameter is_amount_consistent_filter %} = 'Is amount consistent USD' THEN ${is_amount_usd_consistent}
      END ;;
  }

  dimension: is_amount_consistent {
    type: yesno
    group_label: " Boolean"
    sql: ${is_amount_lc_consistent} and ${is_amount_usd_consistent} ;;
    description: "Boolean, true if both amounts (LC or USD) are consistent"
  }
  dimension: is_amount_consistent_lc_or_usd {
    type: yesno
    group_label: " Boolean"
    sql: ${is_amount_lc_consistent} or ${is_amount_usd_consistent} ;;
    description: "Boolean, true if at least one amount (LC or USD) are consistent"
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
    ]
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
  measure: count_child_invoices {
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "count distinct child invoices"
  }

  measure: count_amount_consistent_invoices {
    type: count_distinct
    sql: iff(${is_amount_lc_consistent}='yes',${invoice_id},null) ;;
    description: "count distinct child invoices, is_amount_consistent = true"
  }

  measure: pct_amount_consistent_invoices {
    type: number
    value_format_name: percent_1
    sql: ${count_amount_consistent_invoices} / ${count_child_invoices} ;;
    description: "percentage amount consistent child invoices"
  }

  measure: count_parent_invoices {
    type: count_distinct
    sql: ${parent_invoice_id} ;;
    description: "count distinct invoices"
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent Fivetran sync time, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}._fivetran_synced, CURRENT_TIMESTAMP()) / 60 ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

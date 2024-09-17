include: "/looker/views/dbt_finance/base/fintech_child_invoices.view.lkml"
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

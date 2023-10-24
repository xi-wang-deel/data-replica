include: "/looker/views/dbt_mobility/base/rpt_mobility_deel_vs_legalpad_revenue.view.lkml"
view: +rpt_mobility_deel_vs_legalpad_revenue {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [transaction_id,
             stage_name,
             accounting_type,
             sales_revenue_date,
             revenue_in_usd]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: total_revenue_accounted_deel {
    type: sum
    sql: case when ${accounting_type} = 'Deel' then ${revenue_in_usd} end;;
    drill_fields: [detail*]
    description: "Total revenue from the mobility team as accounted by deel"
  }

  measure: total_revenue_accounted_legalpad {
    type: sum
    sql: case when ${accounting_type} = 'Legalpad' then ${revenue_in_usd} end;;
    drill_fields: [detail*]
    description: "Total revenue from the mobility team as accounted by legalpad (only includes Legalpads revenue)"
  }

  measure: total_revenue {
    type: sum
    sql: ${revenue_in_usd};;
    drill_fields: [detail*]
    description: "Total revenue from the mobility team"
  }

  }

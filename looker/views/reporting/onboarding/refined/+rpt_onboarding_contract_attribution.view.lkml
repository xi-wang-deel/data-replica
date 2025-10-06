include: "../base/rpt_onboarding_contract_attribution.view.lkml"

view: +rpt_onboarding_contract_attribution {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

  set: drill_set_1 {
    fields: [
      salesforce_opportunities.opportunity_id,
      rpt_onboarding_contract_attribution.contract_id,
      revenues.revenue_date,
      revenues.saas_revenue_usd
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#----MEASURES----#
##################

#{

  ###---CONTRACT---###
  measure: count_contracts {
    group_label: "Contract Metrics"
    label: "Count Contracts"
    description: "Count of unique contracts."
    sql: ${dim_contracts.contract_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_contracts_with_opportunity {
    group_label: "Contract Metrics"
    label: "Count Contracts w/ Opportunity"
    description: "Count of unique contracts associated with an opportunity."
    sql:
      count(distinct case
        when ${rpt_onboarding_contract_attribution.attributed_opportunity_id} is not null
          then ${dim_contracts.contract_id}
      end)
    ;;
    type: number
    value_format_name: decimal_0
  }

  measure: perc_contracts_with_opportunity {
    group_label: "Contract Metrics"
    label: "% Contracts w/ Opportunity"
    description: "Percentage of contracts associated with an opportunity."
    sql:
      ${count_contracts_with_opportunity} / nullif(${count_contracts}, 0)
    ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_contracts_with_strong_attribution_opportunity {
    group_label: "Contract Metrics"
    label: "Count Contracts w/ Strong Attribution Opportunity"
    description: "Count of unique contracts associated with an opportunity, where the attribution strength is 'high'."
    sql:
      count(distinct case
        when
          ${rpt_onboarding_contract_attribution.attributed_opportunity_id} is not null
          and ${rpt_onboarding_contract_attribution.attribution_strength} = 'high'
          then ${dim_contracts.contract_id}
      end)
    ;;
    type: number
    value_format_name: decimal_0
  }

  measure: perc_contracts_with_strong_attribution_opportunity {
    group_label: "Contract Metrics"
    label: "% Contracts w/ Strong Attribution Opportunity"
    description: "Percentage of contracts associated with an opportunity, where the attribution strength is 'high'."
    sql:
      ${count_contracts_with_strong_attribution_opportunity} / nullif(${count_contracts}, 0)
    ;;
    type: number
    value_format_name: percent_0
  }

  ###---OPPORTUNITY---###
  measure: count_opportunities {
    group_label: "Opportunity Metrics"
    label: "Count Opportunities"
    description: "Count of unique opportunities."
    sql: ${salesforce_opportunities.opportunity_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_opportunities_with_contracts {
    group_label: "Opportunity Metrics"
    label: "Count Opportunities w/ Contracts"
    description: "Count of unique opportunities associated with at least one contract."
    sql: ${rpt_onboarding_contract_attribution.attributed_opportunity_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_opportunities_with_contracts {
    group_label: "Opportunity Metrics"
    label: "% Opportunities w/ Contracts"
    description: "Percentage of opportunities associated with at least one contract."
    sql:
      ${count_opportunities_with_contracts} / nullif(${count_opportunities}, 0)
    ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_opportunities_with_saas_revenue {
    group_label: "Opportunity Metrics"
    label: "Count Opportunities w/ SaaS Revenue"
    description: "Count of unique opportunities associated with any SaaS revenue."
    sql:
      count(distinct case
        when ifnull(${revenues.saas_revenue_usd}, 0) > 0
          then ${rpt_onboarding_contract_attribution.attributed_opportunity_id}
      end)
    ;;
    type: number
    value_format_name: decimal_0
  }

  measure: perc_opportunities_with_revenue {
    group_label: "Opportunity Metrics"
    label: "% Opportunities w/ SaaS Revenue"
    description: "Percentage of opportunities associated with any SaaS revenue."
    sql:
      ${count_opportunities_with_saas_revenue} / nullif(${count_opportunities}, 0)
    ;;
    type: number
    value_format_name: percent_0
  }

  ###---REVENUE---###
  measure: saas_revenue_usd {
    group_label: "Revenue Metrics"
    label: "SaaS Revenue USD"
    description: "SaaS revenue in USD."
    sql:
      sum(${revenues.saas_revenue_usd})
    ;;
    type: number
    value_format_name: usd_0
  }

  measure: saas_revenue_usd_with_opportunity {
    group_label: "Revenue Metrics"
    label: "SaaS Revenue USD w/ Opportunity"
    description: "SaaS revenue in USD associated with an opportunity."
    sql:
      sum(case
        when ${rpt_onboarding_contract_attribution.attributed_opportunity_id} is not null
          then ${revenues.saas_revenue_usd}
      end)
    ;;
    type: number
    value_format_name: usd_0
  }

  measure: perc_saas_revenue_usd_with_opportunity {
    group_label: "Opportunity Metrics"
    label: "% SaaS Revenue USD w/ Opportunity"
    description: "Percentage of SaaS revenue in USD associated with an opportunity."
    sql:
      ${saas_revenue_usd_with_opportunity} / nullif(${saas_revenue_usd}, 0)
    ;;
    type: number
    value_format_name: percent_0
  }

#}

}

include: "/looker/views/dbt_contracts/base/compensation_report.view.lkml"

view: +compensation_report {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:08/13/24;;
## Updated date:08/13/24;;
## Description:'Model provides detailed insights into salary trends over time. The report aims to offer a more accurate, standardized, and insightful view of compensation patterns across different job titles, industries, and demographic segments.';;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: parameter_cohort_vs_all_contracts {
    label: "View type"
    allowed_value: {label: "All contracts view" value: "all_contracts"}
    allowed_value: {label: "Cohort view (12 months)" value: "cohort"}
    description: "All contracts view - takes into acccount all contracts from a given date.
    Cohort view (12 months) - takes into account only contracts active for at least 12 months from a given date."
    default_value: "all_contracts"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      contract_id,
      date,
      activated_at_month,
      deactivated_at_month,
      annualized_earnings_usd,
      annualized_earnings_usd_365d_ago,
      median_annualized_earnings_usd_now,
      median_annualized_earnings_usd_last_year,
      p50_annualized_earnings_usd
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: seniority_level_group {
    type: string
    group_label: "Seniority fields"
    sql: case
            when ${seniority_level_clean} = 1 then '1 - Junior'
            when ${seniority_level_clean} = 2 then '2 - Mid'
            when ${seniority_level_clean} = 3 then '3 - Senior'
            when ${seniority_level_clean} in (4, 5) then '4 - Lead'
            when ${seniority_level_clean} in (6, 7, 8, 9) then '5 - Management'
            when ${seniority_level_clean} = 10 then '6 - Executive'
          end ;;
    description: "Seniority levels grouped into categories to increase population in each group and assign name to each category."
  }

  dimension: worker_age {
    type: number
    group_label: "Contract fields"
    sql: datediff('year', ${worker_date_of_birth}, current_date) ;;
    description: "Worker age"
  }

  dimension: worker_age_bucket {
    type: string
    group_label: "Contract fields"
    sql: case
            when ${worker_age} between 16 and 24 then '16 - 24'
            when ${worker_age} between 25 and 34 then '25 - 34'
            when ${worker_age} between 35 and 44 then '35 - 44'
            when ${worker_age} between 45 and 54 then '45 - 54'
            when ${worker_age} between 55 and 64 then '55 - 64'
            when ${worker_age} between 65 and 80 then '65 - 80'
          end ;;
    description: "Worker age bucket"
  }

  dimension: worker_employment_type {
    type: string
    group_label: "Contract fields"
    sql: case
            when ${contract_type_group} in ('fixed') then 'IC'
            when ${contract_type_group} in ('eor', 'gp', 'peo') then 'FTE'
          end ;;
    description: "Worker employment type:
                    - IC: IC fixed
                    - FTE: EOR, GP, PEO"
  }

  dimension: pct_yoy_change_annualized_earnings_usd {
    type: number
    label: "% YoY change of Annualized Earnings USD"
    group_label: "Compensation fields"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then null
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null and ${annualized_earnings_usd_365d_ago} > 0 then ${annualized_earnings_usd} / nullif(${annualized_earnings_usd_365d_ago}, 0) - 1
          end;;
    description: "Percentage year-over-year change of annualized earnings (USD). Dimension compares current earnings and earnings from 365 days ago."
    value_format_name: percent_1
  }

  dimension: pct_yoy_change_annualized_earnings {
    type: number
    label: "% YoY change of Annualized Earnings"
    group_label: "Compensation fields"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then null
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_365d_ago} is not null and ${annualized_earnings_365d_ago} > 0 then ${annualized_earnings} / nullif(${annualized_earnings_365d_ago}, 0) - 1
          end;;
    description: "Percentage year-over-year change of annualized earnings. Dimension compares current earnings and earnings from 365 days ago."
    value_format_name: percent_1
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_active_contracts_now {
    type: count_distinct
    label: "Count contracts - now"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' and ${date} = current_date() then ${unique_key}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null and ${date} = current_date() then ${unique_key}
          end;;
    drill_fields: [detail*]
    description: "Count active contracts on the last available date (yesterday)."
  }

  measure: count_active_contracts_last_year {
    type: count_distinct
    label: "Count contracts - last year"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' and ${date} = current_date() - 365 then ${unique_key}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null and ${date} = current_date() then ${unique_key}
          end;;
    drill_fields: [detail*]
    description: "Count active contracts on the corresponding day last year."
  }

  measure: count_active_contracts {
    type: count_distinct
    label: "Count active contracts"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${unique_key}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${unique_key}
          end;;
    drill_fields: [detail*]
    description: "Count active contracts - please use date dimension to break down the data."
  }

  measure: avg_pct_yoy_change_annualized_earnings_usd {
    type: average
    label: "AVG % YoY change annualized earnings USD"
    sql: ${pct_yoy_change_annualized_earnings_usd} ;;
    description: "AVG Percentage year-over-year change of annualized earnings. Measure calculates average out of % YoY change annualized earnings USD."
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: avg_pct_yoy_change_annualized_earnings {
    type: average
    label: "AVG % YoY change annualized earnings"
    sql: ${pct_yoy_change_annualized_earnings} ;;
    description: "AVG Percentage year-over-year change of annualized earnings. Measure calculates average out of % YoY change annualized earnings."
    value_format_name: percent_1
    drill_fields: [detail*]
  }


# ANNUALIZED EARNINGS

# Annualized earnings - YoY change median

  measure: median_annualized_earnings_usd_now {
    type: median
    label: "Median - now"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' and ${date} = current_date() then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null and ${date} = current_date() then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Median annualized earnings in USD on the last available date (yesterday)."
  }

  measure: median_annualized_earnings_usd_last_year {
    type: median
    label: "Median - last year"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' and ${date} = current_date() - 365 then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null and ${date} = current_date() then ${annualized_earnings_usd_365d_ago}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Median annualized earnings in USD on the corresponding day last year."
  }

  measure: pct_yoy_change_median_annualized_earnings_usd {
    type: number
    label: "% YoY median change (now-last_year)"
    group_label: "Annualized Earnings [USD]"
    sql: (${median_annualized_earnings_usd_now} - ${median_annualized_earnings_usd_last_year}) / ${median_annualized_earnings_usd_last_year};;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Year over year percentage change of median annualized earnings in USD between now and corresponding day last year."
  }

# Annualized earnings - averages and percentiles

  measure: avg_annualized_earnings_usd {
    type: average
    label: "Average"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Average annualized earnings in USD - please use date dimension to break down the data."
    hidden: no
  }

  measure: p10_annualized_earnings_usd {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "10th Percentile of Annualized Earnings [USD] - 10% of contracts had compensation lower than this value."
  }

  measure: p25_annualized_earnings_usd {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "25th Percentile of Annualized Earnings [USD] - 25% of contracts had compensation lower than this value."
  }

  measure: p50_annualized_earnings_usd {
    type: percentile
    percentile: 50
    label: "p50 (median)"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Median - 50th Percentile of Annualized Earnings [USD] - 50% of contracts had compensation lower than this value."
  }

  measure: p75_annualized_earnings_usd {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "75th Percentile of Annualized Earnings [USD] - 75% of contracts had compensation lower than this value."
  }

  measure: p90_annualized_earnings_usd {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Annualized Earnings [USD]"
    sql: case
            when {% parameter parameter_cohort_vs_all_contracts %} = 'all_contracts' then ${annualized_earnings_usd}
            when {% parameter parameter_cohort_vs_all_contracts %} = 'cohort' and ${annualized_earnings_usd_365d_ago} is not null then ${annualized_earnings_usd}
          end;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "90th Percentile of Annualized Earnings [USD] - 90% of contracts had compensation lower than this value."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

include: "/looker/views/dbt_contracts/base/fact_contracts_activity.view.lkml"

view: +fact_contracts_activity {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:07/05/24;;
## Updated date:08/10/24;;
## Description: 'This view consolidates main data points that exists at Contract granularity for each given calendar day';;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: breakdown_dimension_selector {
    label: "Parameter: Breakdown dimension selector"
    allowed_value: {label: "Worker: Hiring Country" value: "worker_hiring_country"}
    allowed_value: {label: "Worker: Country" value: "worker_country"}
    allowed_value: {label: "Worker: Hiring Region" value: "worker_hiring_region"}
    allowed_value: {label: "Worker: Job Title Group" value: "worker_job_title_group"}
    allowed_value: {label: "Worker: Seniority" value: "worker_seniority"}
    allowed_value: {label: "Worker: Gender" value: "worker_gender"}
    allowed_value: {label: "Worker: Employment Type" value: "worker_employment_type"}
    allowed_value: {label: "[WIP] Worker: Contract Duration" value: "worker_contract_duration"}
    allowed_value: {label: "Is Remote" value: "worker_remote"}
    allowed_value: {label: "Worker: Age Bucket" value: "worker_age_bucket"}
    allowed_value: {label: "Org: Country" value: "org_country"}
    allowed_value: {label: "[WIP] Org: Region" value: "org_region"}
    allowed_value: {label: "Org: Industry" value: "org_industry"}
    allowed_value: {label: "Org: Segment Size" value: "org_segment_size"}
    allowed_value: {label: "Org: Segment" value: "org_segment"}

    description: "Use this parameter to select a breakdown dimension."
  }

#}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: dynamic_breakdown_dimension {
    type: string
    sql: case
            when {% parameter breakdown_dimension_selector %} = 'worker_hiring_country' then ${contract_owning_legal_entity_country}
            when {% parameter breakdown_dimension_selector %} = 'worker_country' then ${worker_country}
            when {% parameter breakdown_dimension_selector %} = 'worker_hiring_region' then ${contract_owning_legal_entity_deel_region}
            when {% parameter breakdown_dimension_selector %} = 'worker_job_title_group' then ${job_title_clean_grouped}
            when {% parameter breakdown_dimension_selector %} = 'worker_seniority' then ${seniority_level_group}
            when {% parameter breakdown_dimension_selector %} = 'worker_gender' then ${worker_gender}
            when {% parameter breakdown_dimension_selector %} = 'worker_employment_type' then ${worker_employment_type}
            when {% parameter breakdown_dimension_selector %} = 'worker_contract_duration' then ${months_contract_duration_bucket}
            when {% parameter breakdown_dimension_selector %} = 'worker_age_bucket' then ${worker_age_bucket}
            when {% parameter breakdown_dimension_selector %} = 'org_country' then ${client_legal_entity_country}
            when {% parameter breakdown_dimension_selector %} = 'org_region' then 'WIP' -- not present in contracts activity - to be added
            when {% parameter breakdown_dimension_selector %} = 'org_industry' then ${industry}
            when {% parameter breakdown_dimension_selector %} = 'org_segment_size' then ${company_size_segment}
            when {% parameter breakdown_dimension_selector %} = 'org_segment' then ${company_segment}
            when {% parameter breakdown_dimension_selector %} = 'worker_remote' then ${is_working_remotely}
         end
            ;;
    description: "Use this dimension to dinamically control displayed dimensions. Thanks to this you don't need to manually edit a chart or table and select new dimension. Just use Parameter: Breakdown dimension selector."
  }

  dimension: seniority_level_group {
    type: string
    group_label: "Employment Terms"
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
    group_label: "Worker Fields"
    sql: datediff('year', ${worker_date_of_birth}, current_date) ;;
    description: "Worker age"
  }

  dimension: worker_age_bucket {
    type: string
    group_label: "Worker Fields"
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
    group_label: "Contract Core Info"
    sql: case
            when ${contract_type_group} in ('fixed') then 'IC'
            when ${contract_type_group} in ('eor', 'gp', 'peo') then 'FTE'
          end ;;
    description: "Worker employment type:
    - IC: IC fixed
    - FTE: EOR, GP, PEO"
  }

  dimension: is_hired_abroad {
    type: yesno
    group_label: "Employment Terms"
    sql: iff(${contract_owning_legal_entity_country} != ${country}, true, false) ;;
    description: "Flag indicating if worker is hired abroad - worker country is different than hiring country."
  }

  dimension: is_hired_domestically {
    type: yesno
    group_label: "Employment Terms"
    sql: iff(${contract_owning_legal_entity_country} = ${country}, true, false) ;;
    description: "Flag indicating if worker is hired domestically - worker country is the same as hiring country."
  }

  dimension: admin_web_link {
    group_label: "Contract Core Info"
    type: string
    sql: concat(${admin_dash_link}, '/details');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: admin_payslip_link {
    group_label: "Contract Core Info"
    type: string
    sql: concat(${admin_dash_link}, '/payslips');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: date_contract_id {
    type: string
    group_label: "Contract Core Info"
    sql: concat(${date_raw}, ${contract_id}) ;;
  }

  dimension_group: contract_duration {
    type: duration
    group_label: "Contract Core Info"
    sql_start: ${activated_at_raw} ;;
    sql_end: coalesce(${deactivated_at_raw}, current_timestamp());;
    intervals: [month]
    description: "Contract duration from the activation date to deactivation date (if terminated) or current date (if active)"
  }

  dimension: months_contract_duration_bucket {
    type: string
    group_label: "Contract Core Info"
    sql: case
            when ${months_contract_duration} between 0 and 3 then 'A) 0-3 months'
            when ${months_contract_duration} between 4 and 6 then 'B) 4-6 months'
            when ${months_contract_duration} between 7 and 12 then 'C) 7-12 months'
            when ${months_contract_duration} between 13 and 18 then 'D) 13-18 months'
            when ${months_contract_duration} between 19 and 24 then 'E) 19-24 months'
            when ${months_contract_duration} >= 25 then 'F) 24+ months'
          end ;;
    description: "Contract duration - months buckets"
  }


  ############
  #---SETS---#
  ############

  #{

    # ----- Sets of fields for drilling ------
    set: detail {
      fields: [
        admin_dash_link,
        contract_id,
        eor_contracts.employment_country,
        contract_status,
        contract.client_signed_date,
        employee_contract.contractor_signed_date,
        eor_contracts.actual_start_date,
        eor_contracts.employee_legal_name,
        eor_contracts.employee_email,
        company_name,
        client_name,
        client_email,
        eor_name
      ]
    }

  #}

  #################
  #--- MEASURES ---#
  #################

  #{

    measure: count {
      type: count
      group_label: "Contract Info measures"
      description: "Count of every row"
      drill_fields: [detail*]
    }

    measure: distinct_count {
      type: count_distinct
      group_label: "Contract Info measures"
      sql: ${TABLE}."CONTRACT_ID" ;;
      description: "Count distinct contracts"
      drill_fields: [detail*]
    }

    measure: distinct_count_organizations {
      type: count_distinct
      group_label: "Organization measures"
      sql: ${TABLE}."ORGANIZATION_ID" ;;
      description: "Count distinct organizations"
      drill_fields: [detail*]
    }

    measure: total_annual_salary_usd {
      type: sum
      group_label: "Salary measures"
      description: "Sum of annluzaied compensation estimated in USD"
      sql: ${annualized_compensation_estimated_usd} ;;
    }

    measure: count_gp_contracts_using_time_off_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of gp contracts this month that have used time-off in the last 90 days"
      filters: [contract_type_main: "gp", has_time_off_activity_last_90d: "yes"]
    }

    measure: count_eor_contracts_using_time_off_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of eor contracts this month that have used time-off in the last 90 days"
      filters: [contract_type_main: "eor", has_time_off_activity_last_90d: "yes"]
    }

    measure: count_gp_contracts_active_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of gp contracts that are active in the given month"
      filters: [contract_type_main: "gp", is_active_on_date: "yes"]
    }

    measure: count_eor_contracts_active_monthly {
      group_label: "Time off measures"
      type: count_distinct
      sql: ${contract_id} ;;
      description: "The number of eor contracts that are active in the given month"
      filters: [contract_type_main: "eor", is_active_on_date: "yes"]
    }

    measure: ratio_gp_active_monthly {
      group_label: "Time off measures"
      type: number
      value_format_name: percent_2
      description: "The percentage of active gp contracts that used time-off in the given month"
      sql: ${count_gp_contracts_using_time_off_monthly}/ NULLIF(${count_gp_contracts_active_monthly},0) ;;
    }

    measure: ratio_eor_active_monthly {
      group_label: "Time off measures"
      type: number
      value_format_name: percent_2
      description: "The percentage of active eor contracts that used time-off in the given month"
      sql: ${count_eor_contracts_using_time_off_monthly}/ NULLIF(${count_eor_contracts_active_monthly},0) ;;
    }

    measure: avg_annualized_earnings_usd {
      type: average
      label: "Average annualized earnings USD"
      group_label: "Compensation measures"
      sql: ${annualized_earnings_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Average annualized earnings in USD."
    }

    measure: median_annualized_earnings_usd {
      type: median
      label: "Median annualized earnings USD"
      group_label: "Compensation measures"
      sql: ${annualized_earnings_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Median annualized earnings in USD."
    }

    measure: avg_annualized_compensation_usd {
      type: average
      label: "Average annualized compensation USD"
      group_label: "Compensation measures"
      sql: ${annualized_compensation_estimated_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Average annualized compensation in USD."
    }

    measure: median_annualized_compensation_usd {
      type: median
      label: "Median annualized compensation USD"
      group_label: "Compensation measures"
      sql: ${annualized_compensation_estimated_usd} ;;
      value_format_name: currency_value_format
      drill_fields: [detail*]
      description: "Median annualized compensation in USD."
    }

  #}
}

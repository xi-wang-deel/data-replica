view: fact_contracts_activity {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/19/23;;
## Updated date:12/19/23;;
## Description:'This view is the single source of truth for activity related metrics of all contract types';;

#}

##################
#---DIMENSIONS---#
##################


#{

    dimension_group: date {
      type: time
      group_label: "Contract Activity"
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      description: "Any day from 2018 until current date. Should be used to check the activity date concerned."
      sql: ${TABLE}."DATE" ;;
    }

    dimension: is_month_last_day_or_now {
      type: number
      group_label: "Contract Activity"
      sql: ${TABLE}.is_month_last_day_or_now ;;
      description: "Flag to identify if the day of activity is the last day of the month or the current day"
    }

    dimension: is_end_of_quarter_or_now {
      type: number
      group_label: "Contract Activity"
      sql: ${TABLE}.is_end_of_quarter_or_now ;;
      description: "Flag to identify if the day of activity is the last day of the quarter or the current day"
    }

    dimension: contract_id {
      type: number
      group_label: "Contract Activity"
      sql: ${TABLE}.contract_id ;;
      description: "Numerical contract D from Deel platform"
    }

    dimension: client_profile_id {
      type: number
      group_label: "Client info"
      sql: ${TABLE}.client_profile_id ;;
      description: "Client profile ID"
    }

    dimension: contractor_profile_id {
      type: number
      group_label: "Contractor info"
      sql: ${TABLE}.contractor_profile_id ;;
      description: "Contractor profile ID"
    }

    dimension: organization_id {
      type: number
      group_label: "Contract Organization"
      sql: ${TABLE}.organization_id ;;
      description: "Organization ID"
    }

    dimension: team_id {
      type: number
      group_label: "Contract Organization"
      sql: ${TABLE}.team_id ;;
      description: "Team ID"
    }

    dimension: client_last_organization_id {
      type: number
      group_label: "Client info"
      sql: ${TABLE}.client_last_organization_id ;;
      description: ""
    }

    dimension: eor_id {
      type: number
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_id ;;
      description: "Link to EORs table"
    }

    dimension: admin_dash_link {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.admin_dash_link ;;
      description: "Contract admin dashboard link"
    }

    dimension: contract_type {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.contract_type ;;
      description: "Type of contract (payg tasks, time based, etc.)"
    }

    dimension: contract_type_main {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.contract_type_main ;;
      description: "Main contract type:
      1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
      2. EOR
      3. GP
      4. HRIS
      5. PEO"
    }

    dimension: contract_type_group {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.contract_type_group ;;
      description: "Shows the type of contract. There are 3 main contract types deel has;
      1. IC
      a. Pay as you go: pay_as_you_go_time_based, payg_tasks
      b. Fixed-term contract: ongoing_time_based
      c. Milestone: payg_milestones
      2. EOR: eor
      3. Direct Employee
      a. GP: global_payroll
      b. HRIS: hris_direct_employee
      4. PEO: peo"
    }

    dimension: contract_status {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.contract_status ;;
      description: "Current contract status. One of the following values:

      | status                            | definition                                       |
      |-----------------------------------|--------------------------------------------------|
      | new                               |                                                  |
      | under_review                      |                                                  |
      | waiting_for_employee_contract     |                                                  |
      | waiting_for_client_sign           |                                                  |
      | waiting_for_contractor_sign       |                                                  |
      | waiting_for_eor_sign              |                                                  |
      | waiting_for_employee_sign         |                                                  |
      | processing_payment                |                                                  |
      | awaiting_deposit_paymen           |                                                  |
      | in_progress                       |                                                  |
      | rejected                          |                                                  |
      | waiting_for_client_payment        |                                                  |
      | user_cancelled                    |                                                  |
      | cancelled                         |                                                  |
      | completed                         |                                                  |"
    }

    dimension: client_email {
      type: string
      group_label: "Client info"
      sql: ${TABLE}.client_email ;;
      description: "user email address (not being used anymore)"
    }

    dimension: client_name {
      type: string
      group_label: "Client info"
      sql: ${TABLE}.client_name ;;
      description: "generated full name"
    }

    dimension: client_country {
      type: string
      group_label: "Client info"
      sql: ${TABLE}.client_country ;;
      description: "The user's country "
    }

    dimension: contractor_email {
      type: string
      group_label: "Contractor info"
      sql: ${TABLE}.contractor_email ;;
      description: "user email address (not being used anymore)"
    }

    dimension: contractor_name {
      type: string
      group_label: "Contractor info"
      sql: ${TABLE}.contractor_name ;;
      description: "generated full name "
    }

    dimension: contractor_country {
      type: string
      group_label: "Contractor info"
      sql: ${TABLE}.contractor_country ;;
      description: "The user's country"
    }

    dimension: company_name {
      type: string
      group_label: "Contract Organization"
      sql: ${TABLE}.company_name ;;
      description: "The name of the organization when registering on Deel platform"
    }

      dimension: job_title {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.job_title ;;
      description: " "
    }

      dimension: job_title_group {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.job_title_group ;;
      description: "Grouping of the job title family"
    }

    dimension: hiring_country {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.hiring_country ;;
      description: "Hiring country"
    }

    dimension: has_nda_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_NDA_ACTIVE" ;;
      description: "Shows whether there is any ndas active related to this contract"
    }

    dimension: has_dpa_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_DPA_ACTIVE" ;;
      description: "Shows whether there is any dpa active related to this contracte"
    }

    dimension: has_hofy_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_HOFY_ACTIVE" ;;
      description: "TShows whether there is any hofy equipment active related to this contract"
    }

    dimension: has_travel_insurance_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_TRAVEL_INSURANCE_ACTIVE" ;;
      description: "Shows whether there is any travel_insurance active related to this contract"
    }

    dimension: has_wework_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_WEWORK_ACTIVE" ;;
      description: "Shows whether there is any wework access active related to this contract"
    }

    dimension: is_contract_payable_current_month {
      group_label: "Contract Activity"
      type: yesno
      sql: ${TABLE}.is_contract_payable_current_month ;;
      description: "Booelan flag for showing whether the contract is payable at this month.
      A contract is payable if it has any invoice issued in a given month (open, pending, processing, paid)."
    }

    dimension: employment_country {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.employment_country ;;
      description: "Country of employment"
    }

    dimension: employment_state {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.employment_state ;;
      description: "State of employment"
    }

    dimension: eor_name {
      type: string
      group_label: "EOR Contracts"
      sql: case
        when ${TABLE}."EOR_NAME" = 'Credit Control' then 'People 2.0'
        else ${TABLE}."EOR_NAME"
        end ;;
      description: "EOR short name - used for analytical purposes."
    }

    dimension: eor_legal_name {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_legal_name ;;
      description: "EOR legal entity name."
    }

    dimension: eor_type {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_type ;;
      description: "Type of EOR (Employer of Record)."
    }

    dimension: eor_active_type {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_active_type ;;
      description: "Type of eor active state"
    }

    dimension: eor_termination_type {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_termination_type ;;
      description: "EOR termination type"
    }

    dimension: country {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.country ;;
      description: "Contract country"
    }

    dimension: state {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.state ;;
      description: "Country state (location) of the contract"
    }

    dimension: currency {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.currency ;;
      description: "Payment currency of the contract"
    }

    dimension: job_title_name {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.job_title_name ;;
      description: "Name of the contract's job title"
    }

    dimension: eor_is_internal {
      type: yesno
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_is_internal ;;
      description: "Boolean flag to identify if contract is deel internal eor contract."
    }

    dimension: is_payroll_active {
      type: yesno
      group_label: "EOR Contracts"
      sql: ${TABLE}.is_payroll_active ;;
      description: "Boolean showing whether the eor contract has an active payroll"
    }

    dimension: is_shielded {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.is_shielded ;;
      description: "Boolean flag to identify if contract is shielded"
    }

    dimension: is_msa {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.is_msa ;;
      description: "Boolean showing whether the contract type has msa"
    }

    dimension: is_new_contract {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.is_new_contract ;;
      description: "Boolean showing whether the contract is a new contract"
    }

    dimension: is_background_check_eligible {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.is_background_check_eligible ;;
      description: "Boolean showing whether it is background check eligible"
    }

    dimension: has_background_check {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.has_background_check ;;
      description: "True if the contract is associated with a background check"
    }

    dimension: is_activated_or_deactivated {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.is_activated_or_deactivated ;;
      description: ""
    }

    dimension: is_effective {
      type: yesno
      group_label: "Contract Activity"
      sql: ${TABLE}.is_effective ;;
      description: "Boolean showing whether the contract is after effective date"
    }

    dimension: annual_salary_usd {
      type: string
      group_label: "Contract Activity"
      sql: ${TABLE}.annual_salary_usd ;;
      description: "Annual salary in USD"
    }

    dimension_group: completed {
      type: time
      group_label: "Contract Activity"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.completed_date ;;
      description: "Date of (actual) contract completion"
    }

    dimension_group: start {
      type: time
      group_label: "Contract Activity"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.start_date ;;
      description: "Start date of the employee/contractor"
    }

    dimension: previous_date {
      type: date
      group_label: "Contract Activity"
      sql: ${TABLE}.previous_date ;;
      description: "Previous date"
    }

    dimension: next_date {
      type: date
      group_label: "Contract Activity"
      sql: ${TABLE}.next_date ;;
      description: "Next date"
    }

    dimension_group: activated_at {
      type: time
      group_label: "Contract Activity"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.activated_at ;;
      description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
    }

    dimension_group: deactivated_at {
      type: time
      group_label: "Contract Activity"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.deactivated_at ;;
      description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
    }

#}

  ##################
  #---PARAMETERS---#
  ##################

  parameter: timeframe_start_date {
    group_label: "Contract Activity"
    type: date_time
    description: "Timeframe start date."
  }

  parameter: timeframe_end_date {
    type: date_time
    group_label: "Contract Activity"
    description: "Timeframe end date."
  }

  parameter: timeframe_picker {
    group_label: "Contract Activity"
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_date {
    type: string
    group_label: "Contract Activity"
    sql:
        CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${date_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${date_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${date_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${date_quarter}
        END ;;
  }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: date_contract_id {
    type: string
    group_label: "Contract Activity"
    sql: concat(${date_raw}, ${contract_id}) ;;
    primary_key: yes
  }

  dimension: is_start_date {
    type: yesno
    group_label: "Contract Activity"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month', {% parameter timeframe_start_date %}) ;;
  }

  dimension: is_end_date {
    type: yesno
    group_label: "Contract Activity"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month',{% parameter timeframe_end_date %}) ;;
  }

  dimension: is_between_start_end_date {
    type: yesno
    group_label: "Contract Activity"
    sql: ${date_raw} between date_trunc('month', {% parameter timeframe_start_date %}) and last_day({% parameter timeframe_end_date %}) ;;
  }

  dimension: is_remote {
    type: yesno
    group_label: "Contract Activity"
    sql: ${country} != ${hiring_country} ;;
  }

  dimension: is_new {
    type: yesno
    group_label: "Contract Activity"
    sql: ${start_date} = ${date_date} ;;
  }

  dimension: is_ending {
    type: yesno
    group_label: "Contract Activity"
    sql: ${completed_date} = ${date_date} ;;
  }

  ############
  #---SETS---#
  ############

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

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: distinct_count {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Count distinct contracts"
    drill_fields: [detail*]
  }

  measure: count_activated {
    type: sum
    sql: case when ${is_activated_or_deactivated} = 'activated_contract' then 1 else 0 end ;;
    filters: [is_activated_or_deactivated: "activated_contract"]
    drill_fields: [admin_dash_link, contract_id, start_date, client_name, client_email, company_name, eor_name, contract_status]
  }

  measure: count_deactivated {
    type: sum
    sql: case when ${is_activated_or_deactivated} = 'deactivated_contract' then -1 else 0 end ;;
    filters: [is_activated_or_deactivated: "deactivated_contract"]
    drill_fields: [admin_dash_link, contract_id, start_date, client_name, client_email, company_name, eor_name, contract_status]
  }

  measure: total_annual_salary_usd {
    type: sum
    sql: ${annual_salary_usd} ;;
  }

}


view: derived_active_entity_count {

  derived_table: {
    sql:
        select
          case
            when eor_name = 'Credit Control' then 'People 2.0'
            else eor_name
          end as eor_name,
          count(*) as total_count,
          rank() over (order by count(*) desc) AS rnk
        from "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
        where
          is_month_last_day_or_now = 1
          and date_trunc(month, date) = date_trunc(month, current_date())
        group by 1
        order by 2 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}.eor_name ;;
  }

  dimension: total_count {
    type: number
    sql: ${TABLE}.total_count ;;
  }

  dimension: rnk {
    type: number
    sql: ${TABLE}.rnk ;;
  }

  dimension: ranked_eor_name {
    type: string
    sql:
        case
          when ${rnk} < 10 THEN '0'|| ${rnk} || ') ' || ${eor_name}
          else ${rnk} || ') ' || ${eor_name}
        end ;;
  }
}

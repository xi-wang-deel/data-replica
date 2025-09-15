view: access_test {
  sql_table_name:
       -- if dev -- dev_people_analytics.dbt_employees.dim_deel_employees_hris_cleaned
       -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris_cleaned
       ;;

  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }


  parameter: enable_hrbp_filter_str {
    label: "Only HRBPs"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }


  dimension: hr_business_partner {
    type: string
    sql: ${TABLE}.hr_business_partner ;;
    description: "The HR Business Partner (HRBP) assigned to the worker"
  }

  dimension: manager_route_inclusive {
    type: string
    sql: ${TABLE}.manager_route_inclusive ;;
    description: "The hierarchy structure of the managers, including the own worker as the first entry"
  }

  dimension: legal_first_name {
    type: string
    sql: ${TABLE}.legal_first_name ;;
  }

  dimension: legal_first_name_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
      then ${TABLE}.legal_first_name
      else 'No Access' end;;
  }

  dimension: worker_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
  }

  dimension: sfdc_user_id_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.sfdc_user_id
          else 'No Access' end;;
    description: "The Salesforce user ID of that worker"
  }

  dimension: contract_type_main_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.contract_type_main
          else 'No Access' end;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: detailed_status_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.detailed_status
          else 'No Access' end;;
    description: "The detailed status of a worker. Some examples are: offboarding, pending_invite, onboarding_at_risk"
  }

  dimension: termination_end_date_filtered {
    type: date
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.termination_end_date
          else null end;;
    description: "Final date when the contract termination was effective"
  }

  dimension: termination_impact_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.termination_impact
          else 'No Access' end;;
    description: "Impact of termination, primary values are Regrettable / Non-Regrettable."
  }

  dimension: termination_reason_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.termination_reason
          else 'No Access' end;;
    description: "Technical name indicating termination reason"
  }

  dimension: custom_termination_reason_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.custom_termination_reason
          else 'No Access' end;;
    description: ""
  }

  dimension: termination_type_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.termination_type
          else 'No Access' end;;
    description: "Indicates whether the termination is Voluntary or Involuntary"
  }

  dimension: is_eligible_for_rehire_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.is_eligible_for_rehire
          else 'No Access' end;;
    description: "Flag indicating if the contract is eligible to be re-hired."
  }

  dimension: is_future_contract_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_future_contract
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_future_contract
          then 'No'
          else 'No Access'
        end;;
    description: "Boolean to indicate if the contract start date is in a future date"
  }


  dimension: legal_middle_name_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.legal_middle_name
          else 'No Access' end;;
    description: "The worker's legal middle name."
  }

  dimension: legal_last_name_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.legal_last_name
          else 'No Access' end;;
    description: "The worker's legal last name."
  }

  dimension: gender_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.gender
          else 'No Access' end;;
    description: "The worker's gender."
  }

  dimension: nationality_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.nationality
          else 'No Access' end;;
    description: "The worker's nationality."
  }

  dimension: ethnicity_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.ethnicity
          else 'No Access' end;;
    description: "The worker's ethnicity."
  }

  dimension: dietary_restrictions_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.dietary_restrictions
          else 'No Access' end;;
    description: "Worker dietary restrictions"
  }

  dimension: tshirt_size_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.tshirt_size
          else 'No Access' end;;
    description: "Worker size of tshirt"
  }

  dimension: language_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.language
          else 'No Access' end;;
    description: "Worker main language"
  }

  dimension: is_on_visa_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_on_visa
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_on_visa
          then 'No'
          else 'No Access'
        end;;
    description: ""
  }

  dimension: is_accredited_investor_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_accredited_investor
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_accredited_investor
          then 'No'
          else 'No Access'
        end;;
    description: ""
  }

  dimension: phone_number_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.phone_number
          else 'No Access' end;;
    description: "The worker's phone number."
  }

  dimension: contract_deel_region_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.contract_deel_region
          else 'No Access' end;;
    description: "Region the country is in, as defined by the RevOps team"
  }

  dimension: contract_deel_sub_region_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.contract_deel_sub_region
          else 'No Access' end;;
    description: "Sub-region the country is in, as defined by the RevOps team"
  }

  dimension: country_tier_filtered {
    type: number
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.country_tier
          else null end;;
    description: "The tier of a country. It goes from 1 to 4, where 1 is the highest tier and 4 is the lowest."
  }

  dimension: region_tier_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.region_tier
          else 'No Access' end;;
    description: "Tier of the region"
  }

  dimension: original_start_date_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.original_start_date
          else 'No Access' end;;
    description: "The start date when the worker started for the first time"
  }

  dimension: is_correct_finance_department_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_correct_finance_department
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_correct_finance_department
          then 'No'
          else 'No Access'
        end;;
    description: "Boolean for PEOPLE Ops control. It will indicate if the finance_deparment and sot_finance_department columns are aligned"
  }

  dimension: base_pay_currency_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.base_pay_currency
          else 'No Access' end;;
    description: "Compensation Currency."
  }

  dimension: base_pay_scale_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.base_pay_scale
          else 'No Access' end;;
    description: "Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid."
  }

  dimension: flc_multiplier_filtered {
    type: number
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.flc_multiplier
          else null end;;
    description: "Fully Loaded Cost (FLC) multiplier rate. Used within FLC calculations for Full-Time Employee worker types only. Includes estimated employer payroll cost and additional benefits costs, where applicable. Example: Country with 22% estimated employer payroll cost and 15% benefits plan costs would have an FLC of 1.37 = 100% + (22% + 15%)"
  }

  dimension_group: bonus_effective_filtered {
    type: time
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.bonus_effective_date
          else null end;;
    description: "The effective date of bonus variable compensation"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: bonus_currency_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.bonus_currency
          else 'No Access' end;;
    description: "The currency of the bonus"
  }

  dimension: bonus_type_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.bonus_type
          else 'No Access' end;;
    description: "The bonus type"
  }

  dimension: bonus_frequency_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.bonus_frequency
          else 'No Access' end;;
    description: "The frequency that the bonus is paid"
  }

  dimension: target_annual_bonus_pct_base_pay_filtered {
    type: number
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_annual_bonus_pct_base_pay
          else null end;;
    description: "The percentage that the bonus corresponds to the base pay salary"
  }

  dimension: target_annual_bonus_pct_total_compensation_filtered {
    type: number
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_annual_bonus_pct_total_compensation
          else null end;;
    description: "The percentage that the bonus corresponds to the total compensation (base pay + bonus amount)"
  }

  dimension_group: commission_effective_filtered {
    type: time
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.commission_effective_date
          else null end;;
    description: "The effective date of commission variable compensation"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: commission_currency_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.commission_currency
          else 'No Access' end;;
    description: "The currency of the commission"
  }

  dimension: commission_type_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.commission_type
          else 'No Access' end;;
    description: "The commission type"
  }

  dimension: commission_frequency_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.commission_frequency
          else 'No Access' end;;
    description: "The frequency that the commission is paid"
  }

  dimension: equity_level_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.equity_level
          else 'No Access' end;;
    description: ""
  }

  dimension: is_salesforce_user_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_salesforce_user
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_salesforce_user
          then 'No'
          else 'No Access'
        end;;
    description: "Boolean indicating if the worker is a Salesforce user"
  }

  dimension: sfdc_team_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.sfdc_team
          else 'No Access' end;;
    description: "The Salesforce Team of the worker"
  }

  dimension: sfdc_products_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.sfdc_products
          else 'No Access' end;;
    description: "The Salesforce Products of the worker"
  }

  dimension: sfdc_sales_lead_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.sfdc_sales_lead
          else 'No Access' end;;
    description: "The Salesforce Sales Lead of the worker"
  }

  dimension: salesforce_region_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.salesforce_region
          else 'No Access' end;;
    description: "The sales region the user is supporting"
  }

  dimension: salesforce_sub_region_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.salesforce_sub_region
          else 'No Access' end;;
    description: "Sales subregion the user is supporting"
  }

  dimension: user_sales_segment_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.user_sales_segment
          else 'No Access' end;;
    description: "Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified no_business_unit_attributed will be used"
  }

  dimension: ats_request_number_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.ats_request_number
          else 'No Access' end;;
    description: "The request number of the ATS"
  }

  dimension: referred_by_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.referred_by
          else 'No Access' end;;
    description: "The person that referred the worker"
  }

  dimension: is_rehire_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_rehire
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_rehire
          then 'No'
          else 'No Access'
        end;;
    description: "Boolean indicating if the worker is a rehire"
  }

  dimension: source_ats_filtered {
    type: string
    sql: case when contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.source_ats
          else 'No Access' end;;
    description: "The source ATS"
  }

  dimension: is_sponsored_by_deel_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_sponsored_by_deel
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_sponsored_by_deel
          then 'No'
          else 'No Access'
        end;;
    description: ""
  }

  dimension: is_hybrid_filtered {
    type: string
    sql: case when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and ${TABLE}.is_hybrid
          then 'Yes'
          when (contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}') or ${hr_business_partner} = '{{ _user_attributes["name"] }}' or lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes') and not ${TABLE}.is_hybrid
          then 'No'
          else 'No Access'
        end;;
    description: "Boolean indicating if the worker is a hybrid"
  }

  dimension: personal_email_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.personal_email
          else 'No Access' end;;
    description: "The worker's personal email address."
  }

  dimension: date_of_birth_filtered {
    type: date
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.date_of_birth
          else null end;;
    description: "The worker's date of birth."
  }

  dimension: birthday_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.birthday
          else 'No Access' end;;
    description: "Birthday of the person linked to the hris profile"
  }

  dimension: full_address_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.full_address
          else 'No Access' end;;
    description: "The worker's home full address."
  }

  dimension: full_postal_address_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.full_postal_address
          else 'No Access' end;;
    description: "The worker's full postal address."
  }

  dimension: full_contract_address_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.full_contract_address
          else 'No Access' end;;
    description: "The worker's full contract address."
  }

  dimension: street_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.street
          else 'No Access' end;;
    description: "The street part of the worker's address."
  }

  dimension: state_province_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.state_province
          else 'No Access' end;;
    description: "The state or province part of the worker's address."
  }

  dimension: city_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.city
          else 'No Access' end;;
    description: "The city part of the worker's address."
  }

  dimension: zip_code_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.zip_code
          else 'No Access' end;;
    description: "The country part of the worker's address."
  }

  dimension_group: contract_created_at_filtered {
    type: time
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.contract_created_at
          else null end;;
    description: "When contract was created"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: base_pay_rate_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.base_pay_rate
          else null end;;
    description: "Raw compensation amount, not necessarily scaled to annual."
    value_format: "0.00"
  }

  dimension: estimated_usd_base_annual_compensation_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.estimated_usd_base_annual_compensation
          else null end;;
    description: "An estimated conversion of the workers annual base pay in their local currency to USD. The conversion is done getting the latest available conversion rate"
    value_format: "0.00"
  }

  dimension: base_annual_compensation_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.base_annual_compensation
          else null end;;
    description: "Estimated Annual Compensation.
    Null for EOR Employees."
    value_format: "0.00"
  }

  dimension: target_bonus_amount_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_bonus_amount
          else null end;;
    description: ""
  }

  dimension: target_annual_bonus_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_annual_bonus
          else null end;;
    description: ""
  }

  dimension: target_commission_amount_estimated_usd_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_commission_amount_estimated_usd
          else null end;;
    description: "An estimated conversion of the workers commission in their local currency to USD. The conversion is done getting the latest available conversion rate"
    value_format: "0.00"
  }

  dimension: target_bonus_annual_amount_estimated_usd_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.target_bonus_annual_amount_estimated_usd
          else null end;;
    description: "An estimated conversion of the workers bonus in their local currency to USD. The conversion is done getting the latest available conversion rate"
    value_format: "0.00"
  }

  dimension: ote_usd_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.ote_usd
          else null end;;
    description: ""
    value_format: "0.00"
  }

  dimension: on_target_commission_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.on_target_commission
          else null end;;
    description: "The amount paid for the commission"
  }

  dimension: passport_issuing_country_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.passport_issuing_country
          else 'No Access' end;;
    description: ""
  }

  dimension: passport_number_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.passport_number
          else 'No Access' end;;
    description: ""
  }

  dimension: visa_expiration_date_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.visa_expiration_date
          else 'No Access' end;;
    description: ""
  }

  dimension: visa_type_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.visa_type
          else 'No Access' end;;
    description: ""
  }

  dimension: tax_doc_name_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.tax_doc_name
          else 'No Access' end;;
    description: "The name of the document used for tax purposes"
  }

  dimension: tax_doc_number_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.tax_doc_number
          else 'No Access' end;;
    description: "The number of the document in the tax doc name field"
  }

  dimension: ssn_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.ssn
          else 'No Access' end;;
    description: "The Social Security Number of the person linked to the hris profile"
  }

  dimension: company_tax_id_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.company_tax_id
          else 'No Access' end;;
    description: ""
  }

  dimension: company_vat_id_filtered {
    type: string
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.company_vat_id
          else 'No Access' end;;
    description: ""
  }

  dimension: annual_benefits_plan_cost_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.annual_benefits_plan_cost
          else null end;;
    description: "The annual benefits plan, in USD, that each worker on a given country costs to Deel. This value is a fixed value, not related to the workers salary or OTE."
    value_format: "0.00"
  }

  dimension: annual_worker_cost_usd_estimated_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.annual_worker_cost_usd_estimated
          else null end;;
    description: "The worker cost is calculated through the OTE (in USD) * flc multiplier (depending on the contract type and country) + annual_benefits_plan_cost_usd (depending on the contract type and country)"
    value_format: "0.00"
  }

  dimension: monthly_worker_cost_usd_estimated_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.monthly_worker_cost_usd_estimated
          else null end;;
    description: "The annual worker cost usd estimated divided by 12 months"
    value_format: "0.00"
  }

  dimension: compensation_mid_value_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.compensation_mid_value
          else null end;;
    description: ""
    value_format: "0.00"
  }

  dimension: commission_split_percentage_filtered {
    type: number
    sql: case when lower('{{ _user_attributes["has_restricted_access"] }}') = 'yes'
          then ${TABLE}.commission_split_percentage
          else null end;;
    description: ""
    value_format: "0.00\%" 
  }

  dimension: user_attribute {
    type: string
    sql:lower ('{{ _user_attributes["has_restricted_access"] }}') = 'yes';;
  }
}

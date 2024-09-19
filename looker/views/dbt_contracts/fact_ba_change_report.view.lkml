view: fact_ba_change_report {
  sql_table_name:
    -- if dev -- dev_analytics.benefits.fact_ba_change_report
    -- if prod -- analytics.benefits.fact_ba_change_report
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CHARLES_VERRELL' ;;
## Created date:10/05/23;;
## Updated date:10/05/23;;
## Description:'Data Owner: Charles Verell\n\nDEV Owner: Benefits Admin Eng\n\nThis model model for Looker usage based on int_ba_benefits_change_report model\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: union_table {
    type: string
    sql: ${TABLE}.union_table ;;
    description: ""
  }

  dimension: ba_contract_benefit_id {
    type: string
    sql: ${TABLE}.ba_contract_benefit_id ;;
    description: "Id of the ContractBenefit."
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "ID of contract"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract e.g. gp/eor etc."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "When change type was created"
  }

  dimension: change_type {
    type: string
    sql: ${TABLE}.change_type ;;
    description: "Change type dependent on enrollment status "
  }

  dimension: change_event {
    type: string
    sql: ${TABLE}.change_event ;;
    description: "Change type dependent open enrollment or qualifying life event or new hire"
  }

  dimension: employee_id {
    type: number
    sql: ${TABLE}.employee_id ;;
    description: "Employee profiel id"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Admin contract oid"
  }

  dimension: relation_type {
    type: string
    sql: ${TABLE}.relation_type ;;
    description: "The type of relation between Employee and Dependent, whether this person is their Spouse or Child."
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of employee/dependent"
    hidden:  yes
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of employee/dependent"
    hidden:  yes
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "Gender name of employee/dependent"
  }

  dimension_group: birth_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.birth_date ;;
    description: "DOB name of employee/dependent"
    hidden:  yes
  }

  dimension: social_security_number {
    type: string
    sql: ${TABLE}.social_security_number ;;
    description: "SSN name of employee/dependent"
    hidden:  yes
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "Email name of employee/dependent"
    hidden:  yes
  }

  dimension: address_line_1 {
    type: string
    sql: ${TABLE}.address_line_1 ;;
    description: "Address line 1 of employee/dependent"
    hidden:  yes
  }

  dimension: address_line_2 {
    type: string
    sql: ${TABLE}.address_line_2 ;;
    description: "Address line 2 of employee/dependent"
    hidden:  yes
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "City of employee/dependent"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "State of employee/dependent"
  }

  dimension: zip {
    type: string
    sql: ${TABLE}.zip ;;
    description: "ZIP of employee/dependent"
    hidden:  yes
  }

  dimension: home_phone {
    type: string
    sql: ${TABLE}.home_phone ;;
    description: "Home phone of employee/dependent"
    hidden:  yes
  }

  dimension: work_phone {
    type: string
    sql: ${TABLE}.work_phone ;;
    description: "Work phone of dependent - only populated for the dependent"
    hidden:  yes
  }

  dimension: is_full_time_student {
    type: yesno
    sql: ${TABLE}.is_full_time_student ;;
    description: "Whether dependent is a full time student"
  }

  dimension: is_tobacco_user {
    type: yesno
    sql: ${TABLE}.is_tobacco_user ;;
    description: "Whether dependent/employee is a smoker"
  }

  dimension: has_disability {
    type: yesno
    sql: ${TABLE}.has_disability ;;
    description: "Whether dependent/employee has a disability"
  }

  dimension_group: employment_start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employment_start ;;
    description: "When the benefits starts"
  }

  dimension_group: employment_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employment_end ;;
    description: "When the benefit ends"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job title of employee/dependent"
  }

  dimension: salary {
    type: string
    sql: ${TABLE}.salary ;;
    description: "Salary of employee/dependent "
  }

  dimension: salary_currency {
    type: string
    sql: ${TABLE}.salary_currency ;;
    description: "Salary currency of employee/dependent "
  }

  dimension: enrollment_status {
    type: string
    sql: ${TABLE}.enrollment_status ;;
    description: "Benefit enrollment status"
  }

  dimension: benefit_type {
    type: string
    sql: ${TABLE}.benefit_type ;;
    description: "The type of benefit the provider offers"
  }

  dimension: employee_selected_provider_name {
    type: string
    sql: ${TABLE}.employee_selected_provider_name ;;
    description: "Employee selected provider name"
  }

  dimension: employee_selected_plan_name {
    type: string
    sql: ${TABLE}.employee_selected_plan_name ;;
    description: "Plan selected by the employee"
  }

  dimension: employee_period_contribution {
    type: number
    sql: ${TABLE}.employee_period_contribution ;;
    description: "Period contribution of employee"
  }

  dimension: employee_total_contribution {
    label: "Employee Annual Contribution"
    type: number
    sql: ${TABLE}.employee_total_contribution ;;
    description: "This is the anual value the employee committed to pay for the benefit. This total is the result of adding all employee periodical contributions over a full year duration."
  }

  dimension: client_total_contribution {
    label: "Client Annual Contribution"
    type: number
    sql: ${TABLE}.client_total_contribution ;;
    description: "This is the anual value the client committed to pay for the benefit. This total is the result of adding all employee periodical contributions over a full year duration."
  }

  dimension: employee_contribution_value {
    label: "Employee Benefit Amount"
    type: number
    sql: ${TABLE}.employee_contribution_value ;;
    description: "Value contribution of employee"
  }

  dimension: employee_contribution_type {
    type: string
    sql: ${TABLE}.employee_contribution_type ;;
    description: "Contribution type of employee"
  }

  dimension: contribution_period {
    type: string
    sql: ${TABLE}.contribution_period ;;
    description: "The period in which the benefit contribution cost is charged to the Employee"
  }

  dimension: client_period_contribution {
    type: number
    sql: ${TABLE}.client_period_contribution ;;
    description: "The periodic contribution cost the Client has to pay for the benefit. Client and Employee contributions add up to the total benefit cost. This price period is based on contributionPeriod"
  }

  dimension: total_period_contribution {
    type: number
    sql: ${TABLE}.total_period_contribution ;;
    description: "Client period contribution + employee period contribution"
  }

  dimension: beneficiary_type {
    type: string
    sql: ${TABLE}.beneficiary_type ;;
    description: "Whether the person is a Primary or Contingent beneficiary. This affects the priority order when receiving insurance."
  }

  dimension: beneficiary_amount {
    type: number
    sql: ${TABLE}.beneficiary_amount ;;
    description: "The percentage of the benefit that the dependent will receive."
  }

  dimension: qle_event {
    type: string
    sql: ${TABLE}.qle_event ;;
    description: "QLE event type"
  }

  dimension: qle_date {
    type: date
    sql: ${TABLE}.qle_date ;;
    description: "QLE date"
  }

  dimension: qle_status {
    type: string
    sql: ${TABLE}.qle_status ;;
    description: "QLE status"
  }

    dimension: client_employee_contribution_type {
    type: string
    sql: ${TABLE}.client_employee_contribution_type ;;
    description: "The value type of the contribution the client pays for the employee benefit cost. Can be fixed or percentage."
  }

  dimension: client_dependent_contribution_type {
    type: string
    sql: ${TABLE}.client_dependent_contribution_type ;;
    description: "The value type of the contribution the client pays for the dependents cost. Can be fixed or percentage."
  }

  dimension: client_employee_contribution_value {
    type: number
    sql: ${TABLE}.client_employee_contribution_value ;;
    description: "The value of the contribution the client pays for the employee."
  }

  dimension: client_dependent_contribution_value {
    type: number
    sql: ${TABLE}.client_dependent_contribution_value ;;
    description: "The value of the contribution the client pays for the dependents."
  }

  dimension_group: enrolled {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.enrolled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: coverage_start {
    type: time
    label: "Benefit Coverage Start"
    timeframes: [date, week, month]
    sql: CAST(${TABLE}.coverage_start_at AS TIMESTAMP_NTZ) ;;
    description: "The time when the employee benefit coverage started."
  }

  dimension_group: benefit_end_date {
    type: time
    label: "Benefit Coverage End"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.benefit_end_date ;;
    description: "Benefit end date as per benefits admin table"
  }

  dimension_group: benefit_effective_date {
    type: time
    label: "Benefit Billing Start"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.benefit_effective_date ;;
    description: "The time when the employee benefit billing started."
  }

  dimension_group: billing_ended {
    type: time
    label: "Benefit Billing End"
    timeframes: [time, date, week, month]
    sql: CAST(${TABLE}.billing_ended_at AS TIMESTAMP_NTZ) ;;
    description: "The time when the employee benefit billing ended."
  }

  dimension_group: updated_at {
    type: time
    description: "Timestamp when benefit was updated"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
  }

  dimension: is_employee_selected_provider_administered_by_deel {
    type: yesno
    sql: ${TABLE}.is_employee_selected_provider_administered_by_deel ;;
    description: "Flag indicates if provider is administered by Deel in BanAdmin."
  }

  dimension: employee_selected_provider_currency {
    type:  string
    sql: ${TABLE}.employee_selected_provider_currency ;;
    description: "Plan cost currency configured for a provider selected by employee."
  }

  dimension: total_annual_contribution {
    type:  number
    sql: ${TABLE}.total_annual_contribution ;;
    description: "Total annual contribution calculated as employee total contribution + client total contribution."
  }

  dimension: dependent_benefit_amount {
    type:  number
    sql: ${TABLE}.dependent_benefit_amount ;;
    description: "Dependent benefit amount"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

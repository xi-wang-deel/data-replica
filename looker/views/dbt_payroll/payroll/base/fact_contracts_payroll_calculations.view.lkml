view: fact_contracts_payroll_calculations {
  label: "fact_contracts_payroll_calculations"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_contracts_payroll_calculations
   -- if prod -- analytics.dbt_payroll.fact_contracts_payroll_calculations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 03-jul-2024;;
## Updated date: 03-jul-2024;;
## Description: View model with G2N employee earnings, deductions, gross pay, net pay and employer contributions data per payroll cycle;;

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

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "PK"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Reference to contract table"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: g2n_report_id {
    type: string
    sql: ${TABLE}.g2n_report_id ;;
    description: "Reference to G2NReport table"
  }

  dimension: payroll_event_external_id {
    type: string
    sql: ${TABLE}.payroll_event_external_id ;;
    description: "ID of payroll cycle"
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference to entity database"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Reference to organization table"
  }

  dimension: employee_name {
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "The name of employee as recorded in the payroll system"
  }

  dimension: compensation_currency {
    type: string
    sql: ${TABLE}.compensation_currency ;;
    description: "Currency chosen by the contract in the term of employment to receive the money"
  }

  dimension: payroll_legal_entity_name {
    type: string
    sql: ${TABLE}.payroll_legal_entity_name ;;
    description: "Entity name"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Entity country in alpha-2 format"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Identify if it is a REGULAR, OFFCYCLE, PARALLEL payroll cycle"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Identify if the payroll cycle is EOR, GP or PEO"
  }

  dimension: base_salary {
    type: number
    sql: ${TABLE}.base_salary ;;
    description: "Base Salary is the initial rate of compensation an employee receives, excluding any additional benefits, bonuses, or allowances.
It is the fixed amount of money paid to an employee before any deductions or additional earnings are applied.
Hourly contracts don't have a initial fixed rate and the base_salary value will show as zero"
  }

  dimension: gross_pay {
    type: number
    sql: ${TABLE}.gross_pay ;;
    description: "Gross pay is the total amount of money earned by an employee before any deductions. It includes the base salary, bonuses, allowances, and any other forms of compensation.
For hourly contracts, it is the hours worked times the hourly rate plus bonuses, allowances and other additions."
  }

  dimension: net_pay {
    type: number
    sql: ${TABLE}.net_pay ;;
    description: "Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay.
This includes taxes, social security contributions, and other withholdings."
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}.employer_cost ;;
    description: "Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances."
  }

  dimension: employer_contribution {
    type: number
    sql: ${TABLE}.employer_contribution ;;
    description: "Employer contributions refer to the amounts paid by the employer towards benefits such as social security, health insurance, pension funds, and other statutory or voluntary benefits.
These contributions are in addition to the employee's regular salary."
  }

  dimension: employer_other_liabilities {
    type: number
    sql: ${TABLE}.employer_other_liabilities ;;
    description: "Include the employer's liabilities except employee's salary. It includes employer contributions and any other additional costs such as bonuses or allowances."
  }

  dimension: funding_amount {
    type: number
    sql: ${TABLE}.funding_amount ;;
    description: "The funding amount is the total sum required to cover the payroll expenses for the current pay cycle, including gross salaries, employer contributions, and any additional costs."
  }

  dimension: eor_ops_severance_payout {
    type: number
    sql: ${TABLE}.eor_ops_severance_payout ;;
    description: "This field represents any severance payments calculated by the EOR operations team that are due to an employee upon termination or resignation.
It includes any legally mandated or contractually agreed severance amounts."
  }

  dimension: total_severance_pay {
    type: number
    sql: ${TABLE}.total_severance_pay ;;
    description: "Total severance pay is the cumulative amount of severance payments due to an employee.
It includes all severance-related payouts calculated for the employee upon termination or resignation."
  }

  dimension: eor_ops_vacation_accrual_payout {
    type: number
    sql: ${TABLE}.eor_ops_vacation_accrual_payout ;;
    description: "This field includes the payout for accrued vacation days as calculated by the EOR operations team.
It represents the monetary value of unused vacation days that are paid out to the employee"
  }

  dimension: not_paid_through_deel {
    type: number
    sql: ${TABLE}.not_paid_through_deel ;;
    description: "This field indicates any amounts that are not processed through Deel's payroll system.
It could include external payments or benefits managed outside of Deel."
  }

  dimension: paid_through_deel {
    type: number
    sql: ${TABLE}.paid_through_deel ;;
    description: "This field includes all amounts processed and paid through Deel's payroll system.
It encompasses salaries, bonuses, and any other payments managed by Deel."
  }

  dimension: cycle_start_date {
    type: date
    sql: ${TABLE}.cycle_start_date ;;
    description: "Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)"
  }

  dimension: cycle_end_date {
    type: date
    sql: ${TABLE}.cycle_end_date ;;
    description: "Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)"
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

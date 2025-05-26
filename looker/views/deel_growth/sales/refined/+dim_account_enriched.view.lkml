include: "../base/dim_account_enriched.view.lkml"
view: +dim_account_enriched {

  dimension: is_budget_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${finance_budget} is not null
    OR ${hr_budget_enriched} is not null
    OR ${it_budget} is not null
    OR ${marketing_budget} is not null
    ;;
    description: "Boolean field to check if the Account has at least one budget field enriched"
  }

  dimension: is_funding_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${latest_funding_amount} is not null
          OR ${total_funding_amount} is not null
          OR ${latest_funding_round} is not null;;
    description: "Boolean field to check if the Account has at least one funding field enriched"
  }

  dimension: is_hq_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${hq_country_name_enriched} is not null ;;
    description: "Boolean field to check if the Account has enriched HQ"
  }

  dimension: is_employee_count_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${num_employees_enriched} > 0;;
    description: "Boolean field to check if the Account has enriched Employee Count"
  }

  dimension: is_annual_revenue_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${annual_revenue} is not null ;;
    description: "Boolean field to check if the Account has enriched Annual Revenue"
  }

  dimension: is_industry_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${industry} is not null and ${industry} != 'Other'  ;;
    description: "Boolean field to check if the Account has enriched Industry"
  }

  dimension: is_job_opening_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${job_openings} is not null ;;
    description: "Boolean field to check if the Account has enriched Job Openings"
  }

}

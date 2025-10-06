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
  dimension: source_list {
    type: string
    hidden: yes
    group_label: "Data"
    sql: concat('employee=> ', ${TABLE}.NUM_EMPLOYEES_SOURCES_LIST, 'HQ=> ',${TABLE}.HQ_COUNTRY_ISO_2_ENRICHED_SOURCES_LIST) ;;
    description: "String with all sources that enrich the account"
  }

  dimension: is_zoominfo_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${source_list} like '%zoominfo%' ;;
    description: "Boolean field to check if the Account is enriched by Zoominfo"
  }

   dimension: is_cognism_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${source_list} like '%cognism%' ;;
    description: "Boolean field to check if the Account is enriched by Zoominfo"
  }

    dimension: is_linkedin_enriched {
      type: yesno
      group_label: "Booleans"
      sql: ${source_list} like '%linkedin%' ;;
      description: "Boolean field to check if the Account is enriched by Zoominfo"
    }

    measure: count_cognism_enriched {
      group_label: "Counts"
      label: "# Cognism Enriched"
      type: count_distinct
      description: "Count of accounts enriched by cognism"
      sql: ${account_id} ;;
      filters: [is_cognism_enriched: "Yes"]
  }

    measure: count_zoominfo_enriched {
      group_label: "Counts"
      label: "# Zoominfo Enriched"
      type: count_distinct
      description: "Count of accounts enriched by zoominfo"
      sql: ${account_id} ;;
      filters: [is_zoominfo_enriched: "Yes"]
    }

    measure: count_linkedin_enriched {
      group_label: "Counts"
      label: "# Linkedin Enriched"
      type: count_distinct
      description: "Count of accounts enriched by linkedin"
      sql: ${account_id} ;;
      filters: [is_linkedin_enriched: "Yes"]
    }

    measure: count_accounts {
      group_label: "Counts"
      label: "# Accounts"
      type: count_distinct
      description: "Count of accounts"
      sql: ${account_id} ;;
    }

    measure: percent_zoominfo_accounts {
      group_label: "Percentages"
      label: "% Zoominfo Accounts "
      description: "Percentage of accounts enriched by Zoominfo"
      sql: div0(${count_zoominfo_enriched},${count_accounts}) ;;
      value_format_name: percent_2
    }

    measure: percent_cognism_accounts {
      group_label: "Percentages"
      label: "% Cognism Accounts "
      description: "Percentage of accounts enriched by Cognism"
      sql: div0(${count_cognism_enriched},${count_accounts}) ;;
      value_format_name: percent_2
    }

    measure: percent_linkedin_accounts {
      group_label: "Percentages"
      label: "% Linkedin Accounts "
      description: "Percentage of accounts enriched by Linkedin"
      sql: div0(${count_linkedin_enriched},${count_accounts}) ;;
      value_format_name: percent_2
    }

}

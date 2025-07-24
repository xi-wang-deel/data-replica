include: "../base/dim_account_country_enriched.view.lkml"
view: +dim_account_country_enriched {

  dimension: is_cognism_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${country_source_list} like '%cognism%' ;;
    description: "Boolean field to check if the Account Country is enriched by Cognism"
  }

  dimension: is_linkedin_enriched {
    type: yesno
    group_label: "Booleans"
    sql: ${country_source_list} like '%linkedin%' ;;
    description: "Boolean field to check if the Account Country is enriched by Linkedin"
  }

  measure: count_linkedin_enriched {
    group_label: "Counts"
    label: "# Linkedin Account Country Enriched"
    type: count_distinct
    description: "Count of account + country enriched by linkedin"
    sql: ${unique_key} ;;
    filters: [is_linkedin_enriched: "Yes"]
  }

  measure: count_cognism_enriched {
    group_label: "Counts"
    label: "# Cognism Account Country Enriched"
    type: count_distinct
    description: "Count of account + country enriched by cognism"
    sql: ${unique_key} ;;
    filters: [is_cognism_enriched: "Yes"]
  }

  measure: count_distinct {
    group_label: "Counts"
    label: "# Account Country"
    type: count_distinct
    description: "Count of account + country"
    sql: ${unique_key} ;;
  }

  measure: percent_linkedin_accounts {
    group_label: "Percentages"
    label: "% Linkedin Account Country "
    description: "Percentage of accounts + country enriched by Linkedin"
    sql: div0(${count_linkedin_enriched},${count_distinct}) ;;
    value_format_name: percent_2
  }

  measure: percent_cognism_accounts {
    group_label: "Percentages"
    label: "% Cognism Account Country "
    description: "Percentage of accounts + country enriched by Cognism"
    sql: div0(${count_cognism_enriched},${count_distinct}) ;;
    value_format_name: percent_2
  }

 }

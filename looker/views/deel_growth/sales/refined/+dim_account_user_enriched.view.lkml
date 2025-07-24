include: "../base/dim_account_user_enriched.view.lkml"
view: +dim_account_user_enriched {


  measure: count_users {
    group_label: "Counts"
    label: "# Users"
    type: count_distinct
    description: "Count of Account User"
    sql: ${account_user_id} ;;
  }

  measure: count_department_enriched {
    group_label: "Counts"
    label: "# Department Enriched"
    type: count_distinct
    description: "Count of Account User with Department"
    sql: ${account_user_id} ;;
    filters: [department_enriched: "-NULL"]
  }

  measure: count_zoominfo_enriched {
    group_label: "Counts"
    label: "# Zoominfo Contacts"
    type: count_distinct
    description: "Count of Account User enriched by Zoominfo"
    sql: ${account_user_id} ;;
    filters: [is_zoominfo_enriched: "Yes"]
  }

  measure: count_cognism_enriched {
    group_label: "Counts"
    label: "# Cognism Contacts"
    type: count_distinct
    description: "Count of Account User enriched by Cognism"
    sql: ${account_user_id} ;;
    filters: [is_cognism_enriched: "Yes"]
  }

  measure: count_amplitude_enriched {
    group_label: "Counts"
    label: "# Amplitude Contacts"
    type: count_distinct
    description: "Count of Account User enriched by Amplitude"
    sql: ${account_user_id} ;;
    filters: [is_amplitude_enriched: "Yes"]
  }

  measure: percent_department_enriched{
    group_label: "Percentages"
    label: "% Department Enriched "
    description: "Percentage of users enriched with Department"
    sql: div0(${count_department_enriched},${count_users}) ;;
    value_format_name: percent_2
  }

  measure: percent_amplitude_enriched{
    group_label: "Percentages"
    label: "% Amplitude Contacts "
    description: "Percentage of users enriched by Amplitude"
    sql: div0(${count_amplitude_enriched},${count_users}) ;;
    value_format_name: percent_2
  }

  measure: percent_cognism_enriched{
    group_label: "Percentages"
    label: "% Cognism Contacts "
    description: "Percentage of users enriched by Cognism"
    sql: div0(${count_cognism_enriched},${count_users}) ;;
    value_format_name: percent_2
  }

  measure: percent_zoominfo_enriched{
    group_label: "Percentages"
    label: "% Zoominfo Contacts "
    description: "Percentage of users enriched by Zoominfo"
    sql: div0(${count_zoominfo_enriched},${count_users}) ;;
    value_format_name: percent_2
  }


   }

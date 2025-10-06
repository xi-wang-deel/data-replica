include: "../base/fact_integrations.view.lkml"
view: +fact_integrations {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-07
## Updated date: 2025-09-02
## Description:


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: day_diff_from_created_to_activated {
    type: number
    sql: TIMEDIFF('day',${integration_created_at_raw}, ${integration_activated_at_raw}) ;;
    description: "Integration time to value metric. The day difference between the integration is created and activated aka time when integration was first used"
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}.integration_deleted_at is not null ;;
    description: "Flag whether the integration is deleted."
  }

  dimension: gp_legal_entities {
    type: number
    sql: array_size(${gp_legal_entity_ids}) ;;
    description: "number of gp legal entities for the organization"
  }

#}

##################
#----MEASURES----#
##################

#{
measure: count_activated_integration {
    type: count_distinct
    description: "count unique integrations with activated timestamp"
    sql: ${integration_id};;
    filters: [is_activated: "yes"]
    drill_fields: [detail*]
  }

  measure: count_activated_accounting_integration {
    type: count_distinct
    description: "count unique integrations with activated timestamp"
    sql: ${integration_id};;
    filters: [is_activated: "yes",integration_category: "accounting"]
    drill_fields: [detail*]
  }

  measure: count_deleted_integration {
    type: count_distinct
    description: "count unique deleted integrations"
    sql: ${integration_id};;
    filters: [is_deleted: "yes"]
    drill_fields: [detail*]
  }

  measure: count_accounting_synced_within_first_week_integration {
    type: count_distinct
    description: "count unique accounting integrations synced within the first week"
    sql: ${integration_id};;
    filters: [is_accounting_first_sync_within_first_week_since_connected: "yes", is_activated: "yes",integration_category: "accounting"]
    drill_fields: [detail*]
  }

  measure: perc_accounting_integrations_with_accounting_synced_within_first_week {
    type: number
    description: "Perc of unique accounting integrations synced within the first week"
    sql:  iff(${count_activated_accounting_integration} > 0, ${count_accounting_synced_within_first_week_integration}/${count_activated_accounting_integration}, NULL);;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: count_accounting_synced_within_first_month_integration {
    type: count_distinct
    description: "count unique accounting integrations synced within the first month"
    sql: ${integration_id};;
    filters: [is_accounting_first_sync_within_first_month_since_connected: "yes", is_activated: "yes",integration_category: "accounting"]
    drill_fields: [detail*]
  }

  measure: perc_accounting_integrations_with_accounting_synced_within_first_month {
    type: number
    description: "Perc of unique accounting integrations synced within the first month"
    sql:  iff(${count_activated_accounting_integration} > 0, ${count_accounting_synced_within_first_month_integration}/${count_activated_accounting_integration}, NULL);;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: count_organization {
    type: count_distinct
    description: "count unique organizations"
    sql: ${organization_uuid};;
    drill_fields: [detail*]
  }

  measure: count_integration_category {
    type: count_distinct
    description: "count unique integration categories"
    sql: ${integration_category};;
    drill_fields: [detail*]
  }

  measure: avg_integration_ttv {
    type: average
    description: "the average day differences between created time to activated time of integrations"
    sql: ${day_diff_from_created_to_activated};;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: median_integration_ttv {
    type: median
    description: "the median day differences between created time to activated time of integrations"
    sql: ${day_diff_from_created_to_activated};;
    drill_fields: [detail*]
  }

  measure: total_enabled_gp_entities {
    type: sum_distinct
    sql_distinct_key: ${integration_id} ;;
    description: "total enabled unique gp entities"
    sql: ${count_of_enabled_gp_entities};;
    drill_fields: [detail*]
  }

  measure: org_level_average_days_to_activation_from_first_invoice_due_date {
    type: average
    group_label: "Activation Timing"
    description: "the average day differences between the organization's first invoice due date to when this integration was activated"
    sql: ${days_to_activation_from_first_invoice_due_date};;
    filters: [is_first_accounting_activation_for_org: "yes", integration_category: "accounting"]
    value_format_name: decimal_1
    drill_fields: [detail*]
  }
  
#}

}

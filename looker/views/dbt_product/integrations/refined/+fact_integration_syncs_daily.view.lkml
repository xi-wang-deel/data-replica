
  include: "/looker/views/dbt_product/integrations/base/fact_integration_syncs_daily.view.lkml"
  view: +fact_integration_syncs_daily {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-11
## Updated date: 2024-03-11
## Description: This table returns GP integration sync events per day per external employee. It is designed to find GP sync errors of employees to report on outstanding (unresolved) errors over time.


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{

    set: detail {
      fields: [
        sync_id,
        resource_id,
        integration_id,
        external_employee_id,
        raw_external_employee_id,
        legal_entity_id,
        organization_id,
        integration_name,
        sync_status,
        sync_item,
        error_message,
        number_of_days_to_resolve,
        number_of_days_still_outstanding,
        is_synced,
        is_outstanding,
        is_now_outstanding,
        is_resolved,
        is_resolved_next_date,
        sync_created_at_date

      ]
    }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{

    measure: count_gp_sync_attempts {
      type: count_distinct
      description: "count gp sync attempt"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: count_successful_gp_syncs {
      type: count_distinct
      filters: [is_synced: "yes"]
      description: "count successful gp syncs"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: pct_gp_synced_successfully {
      type: number
      description: "pct of gp syncs succeeded"
      value_format_name: percent_1
      sql: iff(${count_gp_sync_attempts} > 0, ${count_successful_gp_syncs}/${count_gp_sync_attempts}, NULL) ;;
      drill_fields: [detail*]
    }

    measure: count_gp_errors {
      group_label: "GP errors"
      type: count_distinct
      filters: [is_synced: "no"]
      description: "count gp sync errors"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: accumulative_count_gp_errors {
      group_label: "GP errors"
      type: running_total
      description: "running total of gp sync errors"
      sql: ${count_gp_errors} ;;
      drill_fields: [detail*]
    }

    measure: pct_gp_syncs_failed {
      type: number
      description: "pct of gp syncs failed"
      value_format_name: percent_1
      sql: iff(${count_gp_sync_attempts} >0, ${count_gp_errors}/${count_gp_sync_attempts}, NULL) ;;
      drill_fields: [detail*]
    }

    measure: count_outstanding_gp_errors {
      group_label: "GP errors"
      type: count_distinct
      filters: [is_synced: "no",is_outstanding: "yes"]
      description: "count outstanding gp sync errors"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: pct_gp_errors_outstanding {
      type: number
      description: "pct of gp errors are outstanding"
      value_format_name: percent_1
      sql: iff(${count_gp_errors} > 0, ${count_outstanding_gp_errors}/${count_gp_errors}, NULL) ;;
      drill_fields: [detail*]
    }

    measure: count_current_outstanding_gp_errors {
      group_label: "GP errors"
      type: count_distinct
      filters: [is_synced: "no",is_now_outstanding: "yes"]
      description: "count current outstanding gp sync errors"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: count_resolved_gp_errors {
      group_label: "GP errors"
      type: count_distinct
      filters: [is_synced: "no",is_resolved: "yes"]
      description: "count number of gp sync errors ended up being resolved"
      sql: ${sync_id} ;;
      drill_fields: [detail*]
    }

    measure: pct_gp_errors_resolved {
      type: number
      description: "pct of gp errors resolved"
      value_format_name: percent_1
      sql: iff(${count_gp_errors} > 0, ${count_resolved_gp_errors}/${count_gp_errors}, NULL) ;;
      drill_fields: [detail*]
    }

    measure: avg_days_to_resolve_error {
      group_label: "GP errors"
      type: average
      value_format_name: decimal_1
      description: "average days it takes to resolve gp sync errors"
      filters: [is_last_in_error_group: "yes"]
      sql: ${number_of_days_to_resolve} ;;
      drill_fields: [detail*]
    }

    measure: median_days_to_resolve_error {
      group_label: "GP errors"
      type: median
      value_format_name: decimal_1
      filters: [is_last_in_error_group: "yes"]
      description: "median days it takes to resolve gp sync errors"
      sql: ${number_of_days_to_resolve} ;;
      drill_fields: [detail*]
    }

    measure: avg_days_current_errors_remain_outstanding {
      group_label: "GP errors"
      type: average
      value_format_name: decimal_1
      description: "average days current outstanding errors remained outstanding"
      sql: ${number_of_days_still_outstanding} ;;
      drill_fields: [detail*]
    }

    measure: median_days_current_errors_remain_outstanding {
      group_label: "GP errors"
      type: median
      value_format_name: decimal_1
      description: "median days current outstanding errors remained outstanding"
      sql: ${number_of_days_still_outstanding} ;;
      drill_fields: [detail*]
    }

    measure: count_integration_id {
      type: count_distinct
      description: "count distinct integration id"
      sql: ${integration_id} ;;
      drill_fields: [detail*]
    }

    measure: count_resource_id {
      type: count_distinct
      description: "count distinct resource id"
      sql: ${resource_id} ;;
      drill_fields: [detail*]
    }

    measure: count_unique_employee_id {
      type: count_distinct
      description: "count distinct external employee id with sync attempts"
      sql: ${external_employee_id} ;;
      drill_fields: [detail*]
    }

    measure: count_synced_unique_employee_id {
      type: count_distinct
      filters: [is_synced: "yes"]
      description: "count distinct synced external employee id"
      sql: ${external_employee_id} ;;
      drill_fields: [detail*]
    }

    measure: count_unique_employee_id_synced_with_errors {
      type: count_distinct
      filters: [is_synced : "no"]
      description: "count distinct external employee id with sync errors"
      sql: ${external_employee_id} ;;
      drill_fields: [detail*]
    }

    measure: pct_employee_id_synced_with_errors {
      type: number
      description: "pct of external employee id with sync errors"
      value_format_name: percent_1
      sql: iff(${count_unique_employee_id} > 0, ${count_unique_employee_id_synced_with_errors}/${count_unique_employee_id}, NULL) ;;
      drill_fields: [detail*]
    }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }

include: "../base/fact_demo_account_events.view.lkml"

view: +fact_demo_account_events {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2025-03-18
## Updated date: 2025-03-18
## Description: Metrics on demo account generation attempts


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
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
  measure: num_account_generation_started {
    type: count_distinct
    sql: ${demo_email};;
    description: "Unique demo accounts that started creation"
    value_format_name: decimal_0
  }

  measure: num_accounts_generated {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} THEN ${demo_email} END ;;
    description: "Unique demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_system_generated_accounts {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} AND ${account_type} = 'system-generated' THEN ${demo_email} END ;;
    description: "Unique system-generated demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_user_generated_accounts {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} AND ${account_type} = 'user-generated' THEN ${demo_email} END ;;
    description: "Unique user-generated demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_users_completed {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} THEN ${user_email} END ;;
    description: "Unique users who completed at least one account"
    value_format_name: decimal_0
  }

  measure: num_errors {
    type: count
    sql: CASE WHEN ${is_error} THEN 1 END ;;
    description: "Total number of errors encountered"
    value_format_name: decimal_0
  }

  measure: avg_completion_time {
    type: average
    sql: ${account_creation_duration_in_minutes} ;;
    description: "Average time taken to create an account (in minutes)"
    value_format_name: decimal_2
  }
}

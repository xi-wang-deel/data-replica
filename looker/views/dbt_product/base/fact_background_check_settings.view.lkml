view: fact_background_check_settings {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_background_check_settings
   -- if prod -- analytics.onboarding.fact_background_check_settings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:11/30/24;;
## Updated date:11/30/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique ID for the record"
  }

  dimension: background_check_setting_id {
    type: number
    sql: ${TABLE}.background_check_setting_id ;;
    description: "Unique Id for the record"
  }

  dimension: background_check_setting_public_id {
    type: string
    sql: ${TABLE}.background_check_setting_public_id ;;
    description: "public unique Id for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique Id for the organization that has enabled the setting"
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}.team_id ;;
    description: "Unique ID for the team that is requesting the BGC"
  }

  dimension: package_id {
    type: number
    sql: ${TABLE}.package_id ;;
    description: "Unique ID for the type of BGC package that is automated"
  }

  dimension: check_individual_item_id {
    type: number
    sql: ${TABLE}.check_individual_item_id ;;
    description: "Unique ID for the type of individual BGC that is automated"
  }

  dimension: allow_background_check_storage {
    type: yesno
    sql: ${TABLE}.allow_background_check_storage ;;
    description: "Boolean for the organization allowing us to store BGC results"
  }

  dimension: auto_create_background_check {
    type: yesno
    sql: ${TABLE}.auto_create_background_check ;;
    description: "Boolean for the organization creating a BGC every time a contract gets created"
  }

  dimension: request_background_check_on_eor_quote_generation {
    type: yesno
    sql: ${TABLE}.request_background_check_on_eor_quote_generation ;;
    description: "Boolean for the organization not allowing a worker to countersigned unless the BGC is approved"
  }

  dimension: is_signature_dependency_enabled {
    type: yesno
    sql: ${TABLE}.is_signature_dependency_enabled ;;
    description: "Boolean for is the setting enabled"
  }

  dimension: is_eor_blocked {
    type: yesno
    sql: ${TABLE}.is_eor_blocked ;;
    description: "Boolean for the EOR being blocked from countersigning"
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}.is_contractor_blocked ;;
    description: "Boolean for the contractor being blocked from countersigning"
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
    description: "timestamp for record creation"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "timestamp for record last update"
  }

#}

}

include: "../base/gainsight_activity_timeline.view.lkml"

view:  +gainsight_activity_timeline {

########################
#------DIMENSIONS------#
########################

#{

  dimension: is_client_readiness_delay {
    group_label: "Activity Timeline Booleans"
    label: "Is Client Readiness Delay"
    type: yesno
    sql:
      case
        when ${onboarding_delay_reason} like '%Client%'
          then true
        else false
      end
    ;;
  }

#}



######################
#------MEASURES------#
######################

#{

  measure: count_distinct_activity {
    label: "Count Distinct Activity"
    type: count_distinct
    sql: ${activity_timeline_id} ;;
    description: "Count of distinct activities."
    drill_fields: [activity_timeline_success_tracking_detail*]
  }

  measure: count_onboarding_activity_delayed {
    group_label: "SP Measures"
    type: count_distinct
    sql: ${TABLE}.activity_timeline_id ;;
    description: "Number of times the success plan was delayed."
    filters: [onboarding_timeline_update_type: "Delayed"]
    drill_fields: [activity_timeline_success_plan_detail*]
  }

#}

######################
#--------SETS--------#
######################

#{

  set: activity_timeline_success_plan_detail {
    fields: [
      cs_onboarding.success_plan_id,
      cs_onboarding.success_plan_name,
      dim_organization.account_name,
      cs_onboarding.obm,
      activity_date,
      onboarding_delay_reason,
      notes_plain_text,
      onboarding_timeline_update_type
    ]
  }

  set: activity_timeline_success_tracking_detail {
    fields: [
      activity_timeline_id,
      dim_organization.organization_id,
      dim_organization.company_name,
      gong_link,
      created_date,
      owner_name,
      subject,
      duration_in_mins,
      source,
      type_name,
      avg_scorecard_score,
      has_scorecard,
      is_conversation_host,
      external_participants_enriched,
      internal_participants
    ]
  }

#}

}

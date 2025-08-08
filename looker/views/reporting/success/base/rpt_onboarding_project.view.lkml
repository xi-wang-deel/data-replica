view: rpt_onboarding_project {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_success.rpt_onboarding_project
   -- if prod -- analytics.rpt_success.rpt_onboarding_project
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: onboarding_project_id {
    type: string
    sql: ${TABLE}.onboarding_project_id ;;
    description: "Salesforce ID for the onboarding project."
  }

  dimension: account_id {
    group_label: "Identifiers"
    label: "Account ID"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Salesforce Account ID associated with the organization."
  }

  dimension: success_plan_id {
    group_label: "Identifiers"
    label: "Success Plan ID"
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "Gainsight ID for the success plan."
  }

  dimension: assignment_delay_reason {
    group_label: "String Dimensions"
    label: "Assignment Delay Reason"
    type: string
    sql: ${TABLE}.assignment_delay_reason ;;
    description: "Assignment delay reason."
  }

  dimension: onboarding_journey {
    group_label: "String Dimensions"
    label: "Onboarding Journey"
    type: string
    sql: ${TABLE}.onboarding_journey ;;
    description: "Onboarding journey of the onboarding project."
  }

  dimension: onboarding_status {
    group_label: "String Dimensions"
    label: "Onboarding Status"
    type: string
    sql: ${TABLE}.onboarding_status ;;
    description: "Onboarding status of the onboarding project."
  }

  dimension: skill_record {
    group_label: "String Dimensions"
    label: "Skill Record"
    type: string
    sql: ${TABLE}.skill_record ;;
    description: "Skill record associated with the onboarding project."
  }

  dimension: opportunity_owner_region {
    group_label: "String Dimensions"
    label: "Opportunity Owner Region"
    type: string
    sql: ${TABLE}.opportunity_owner_region ;;
    description: "Region of the opportunity owner."
  }

  dimension: opportunity_owner_sub_region {
    group_label: "String Dimensions"
    label: "Opportunity Owner Sub-Region"
    type: string
    sql: ${TABLE}.opportunity_owner_sub_region ;;
    description: "Sub-region of the opportunity owner."
  }

  dimension: opportunity_owner_segment {
    group_label: "String Dimensions"
    label: "Opportunity Owner Segment"
    type: string
    sql: ${TABLE}.opportunity_owner_segment ;;
    description: "Segment of the opportunity owner."
  }

  dimension: onboarding_assignment_team {
    group_label: "String Dimensions"
    label: "Opportunity Owner Segment"
    type: string
    sql: ${TABLE}.onboarding_assignment_team ;;
    description: "Regional onboarding director."
  }

  dimension: business_days_to_assign {
    group_label: "Numeric Dimensions"
    label: "Business Days to Assign"
    type: number
    sql: ${TABLE}.business_days_to_assign ;;
    description: "Number of business days between Created Date and Onboarding Assignment Date."
  }

  dimension: days_to_assign {
    group_label: "Numeric Dimensions"
    label: "Days to Assign"
    type: number
    sql: ${TABLE}.days_to_assign ;;
    description: "Number of days between Created Date and Onboarding Assignment Date."
  }

  dimension: hours_since_creation {
    group_label: "Numeric Dimensions"
    label: "Days Since Creation"
    type: number
    sql: ${TABLE}.hours_since_creation ;;
    description: "Number of hours between Created Timestamp and Current Timestamp."
  }

  dimension: days_since_creation {
    group_label: "Numeric Dimensions"
    label: "Days Since Creation"
    type: number
    sql: ${TABLE}.days_since_creation ;;
    description: "Number of days between Created Date and Current Date."
  }

  dimension: is_unassigned {
    group_label: "Flags"
    label: "Is Unassigned"
    type: yesno
    sql: ${TABLE}.is_unassigned ;;
    description: "Flag determining whether or not the onboarding project is still unassigned (no Onboarding Assignment Date)."
  }

  dimension: has_assignment_delay_reason {
    group_label: "Flags"
    label: "Has Assignment Delay Reason"
    type: yesno
    sql: ${TABLE}.has_assignment_delay_reason ;;
    description: "Flag determining whether or not the onboarding project has a reason for an assignment delay."
  }

  dimension: is_sla_breach {
    group_label: "Flags"
    label: "Is SLA Breach"
    type: yesno
    sql: ${TABLE}.is_sla_breach ;;
    description: "Flag determining whether or not the onboarding project is in breach of the SLA (unassigned for more than 24h since creation)."
  }

  dimension_group: created {
    type: time
    timeframes: [
      time,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_timestamp ;;
    description: "Timestamp when the onboarding project was created."
  }

  dimension_group: onboarding_assignment {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.onboarding_assignment_date ;;
    description: "Date when the onboarding project was assigned."
  }

#}

}

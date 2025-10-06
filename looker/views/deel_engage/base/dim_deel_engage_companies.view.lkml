view: dim_deel_engage_companies {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_companies
   -- if prod -- analytics.engage.dim_deel_engage_companies
  ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension_group: engage_enabled_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.engage_enabled_date ;;
    description: "The date when the Engage was enabled in the product"
  }

  dimension_group: performance_module_enabled_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.performance_module_enabled_at ;;
    description: "The date the performance module was first enabled for the organization"
  }

  dimension_group: career_module_enabled_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.career_module_enabled_at ;;
    description: "The date the careers module was first enabled for the organization"
  }

  dimension_group: learning_module_enabled_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.learning_module_enabled_at ;;
    description: "The date the learning module was first enabled for the organization"
  }

  dimension_group: survey_module_enabled_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.survey_module_enabled_at ;;
    description: "The date the survey module was first enabled for the organization"
  }

  dimension_group: success_handoff {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.success_handoff_date ;;
    description: "The date of successful handoff in gainsight"
  }

 dimension_group: first_assignment_created {
  group_label: "First Assignment Timestamp"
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
  sql: ${TABLE}.first_assignment_created_at ;;
  description: "The timestamp when the company first created an assignment"
}

dimension_group: first_career_assignment_at {
  group_label: "First Career Assignment Timestamp"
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
  sql: ${TABLE}.first_career_assignment_at ;;
  description: "First career assignment created by the organization"
}

dimension_group: first_goal_assignment_at {
  group_label: "First Goal Assignment Timestamp"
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
  sql: ${TABLE}.first_goal_assignment_at ;;
  description: "First goal assignment timestamp created by the organization"
}

dimension_group: first_journey_assignment_at {
  group_label: "First Journey Assignment Timestamp"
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
  sql: ${TABLE}.first_journey_assignment_at ;;
  description: "First learning assignment timestamp created by the organization"
}

dimension_group: first_survey_assignment_at {
  group_label: "First Survey Assignment Timestamp"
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
  sql: ${TABLE}.first_survey_assignment_at ;;
  description: "First survey assignment timestamp created by the organization"
}

dimension_group: first_review_assignment_at {
  group_label: "First Review Assignment Timestamp"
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
  sql: ${TABLE}.first_review_assignment_at ;;
  description: "First review assignment timestamp created by the organization"
}

dimension_group: fiftieth_assignment_at {
  group_label: "50th Assignment Timestamp"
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
  sql: ${TABLE}.fiftieth_assignment_at ;;
  description: "The fiftieth (50th) assignment timestamp created by the organization"
}

dimension_group: tenth_assignment_at {
  group_label: "10th Assignment Timestamp"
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
  sql: ${TABLE}.tenth_assignment_at ;;
  description: "The tenth (10th) assignment timestamp created by the organization"
}

dimension: days_to_first_goal_assignment {
  label: "Days to First Goal Assignment"
  type: number
  sql: ${TABLE}.days_to_first_goal_assignment ;;
  description: "The number of days from engage enabled to the first goal assignment"
}

dimension: days_to_first_journey_assignment {
  label: "Days to First Journey Assignment"
  type: number
  sql: ${TABLE}.days_to_first_journ_assignment ;;
  description: "The number of days from engage enabled to the first journey assignment"
}

dimension: days_to_first_review_assignment {
  label: "Days to First Review Assignment"
  type: number
  sql: ${TABLE}.days_to_first_review_assignment ;;
  description: "The number of days from engage enabled to the first review assignment"
}

dimension: days_to_first_survey_assignment {
  label: "Days to First Survey Assignment"
  type: number
  sql: ${TABLE}.days_to_first_survey_assignment ;;
  description: "The number of days from engage enabled to the first survey assignment"
}

dimension: days_to_first_assignment {
  label: "Days to First Assignment"
  type: number
  sql: ${TABLE}.days_to_first_assignment ;;
  description: "The number of days from engage enabled to the first goal assignment"
}

dimension: days_1st_to_10th_assignment {
  label: "Days 1 to 10 Assignment"
  type: number
  sql: datediff('day',${TABLE}.first_assignment_created_at ,${TABLE}.tenth_assignment_at) ;;
  description: "The number of days from 1st to 10th Assignment"
}

dimension: days_10th_to_50th_assignment {
  label: "Days 10 to 50 Assignment"
  type: number
  sql: datediff('day', ${TABLE}.tenth_assignment_at, ${TABLE}.fiftieth_assignment_at) ;;
  description: "The number of days from 10th to 50th Assignment"
}

dimension: days_to_first_career_assignment {
  label: "Days to First Career Assignment"
  type: number
  sql: ${TABLE}.days_to_first_career_assignment ;;
  description: "The number of days from engage enabled to the first career assignment"
}

dimension: days_signed_to_start {
  type: number
  sql: ${TABLE}.days_signed_to_start ;;
  description: "The days between the order form signed date and the order form product start date"
}

dimension: days_start_to_enabled {
  type: number
  sql: ${TABLE}.days_start_to_enabled ;;
  description: "The days between the order form product start date and the engage enabled date"
}

  dimension: days_enabled_to_performance_module {
    type: number
    sql: ${TABLE}.days_enabled_to_performance_module ;;
    description: "The days between the organization enabled date and the performance module enabled date"
  }

  dimension: days_enabled_to_career_module {
    type: number
    sql: ${TABLE}.days_enabled_to_career_module ;;
    description: "The days between the organization enabled date and the career module enabled date"
  }

  dimension: days_enabled_to_learning_module {
    type: number
    sql: ${TABLE}.days_enabled_to_learning_module ;;
    description: "The days between the organization enabled date and the learning module enabled date"
  }

  dimension: days_enabled_to_survey_module {
    type: number
    sql: ${TABLE}.days_enabled_to_survey_module ;;
    description: "The days between the organization enabled date and the survey module enabled date"
  }

dimension: days_enabled_to_worker {
  type: number
  sql: ${TABLE}.days_enabled_to_worker ;;
  description: "The days between the day the organization was enabled and the first active worker"
}

dimension: days_worker_to_assignment {
  type: number
  sql: ${TABLE}.days_worker_to_assignment ;;
  description: "The days between the first worker made active and the first assignment"
}

dimension: days_workers_to_success_handoff {
  type: number
  sql: ${TABLE}.days_workers_to_success_handoff ;;
  description: "The days between the organization first worker activated date and the success handoff date"
}

dimension: days_enabled_to_success_handoff {
  type: number
  sql: ${TABLE}.days_enabled_to_success_handoff ;;
  description: "The days between the organization enabled date and the success handoff date"
}

dimension_group: signed_date {
  group_label: "OF Signed At Timestamp"
  type: time
  timeframes: [
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.signed_date ;;
  description: "The date the Order Form was signed for the Deel Engage product"
}

dimension_group: product_start_date {
  group_label: "OF Start Date Timestamp"
  type: time
  timeframes: [
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.product_start_date ;;
  description: "The date the Deel Engage is set to start based on the Order Form date"
}

dimension_group: first_worker_assigned_date {
  group_label: "First Worker Assigned Date"
  type: time
  timeframes: [
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.first_worker_assigned_date ;;
  description: "The date the first worker was added to Deel Engage"
}

  dimension: days_first_worker_to_activated {
    type: number
    sql: ${TABLE}.days_first_worker_to_activated ;;
    description: "The days between the first worker that is activated and the 30% of workers activated"
  }

  dimension_group: org_activated_date {
    group_label: "Org Activated Date"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.org_activated_date ;;
    description: "The first date when 30% of committed seats have been activated i.e. 30% of workers activated"
  }

  dimension_group: churn_date {
    group_label: "Churn Date"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.churn_date ;;
    description: "The first date the organization disabled Deel Engage."
  }

  dimension: churned_before_success_handoff {
    label: "Churned during Onboarding"
    type: yesno
    sql: ${TABLE}.churned_before_success_handoff ;;
    description: "Indicates whether the organization churned before completing the Success Handoff milestone"
  }

  dimension: workers_when_adopted {
    type: number
    sql: ${TABLE}.workers_when_adopted ;;
    description: "The days between engage enabled and when an org is adopted i.e. 30% of workers each have an assignment"
  }

  dimension_group: adopted_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.adopted_date ;;
    description: "The actual timestamp when the organization become adopted i.e. the 30th percentile of active workers has an assignment"
  }

  dimension: days_to_adopted_timestamp {
    type: number
    sql: ${TABLE}.days_to_adopted_timestamp ;;
    description: "The days between engage enabled and when an org is adopted i.e. 30% of workers each have an assignment"
  }

  dimension: engage_admin_email {
  type: string
  sql: ${TABLE}.engage_admin_email ;;
  description: "Email of the primary (most active) Deel Engage Admin"
}

#}

#{

#}

}

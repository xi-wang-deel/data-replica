view: dim_deel_engage_goals {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_goals
   -- if prod -- analytics.engage.dim_deel_engage_goals
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/31/25;;
## Updated date:03/31/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: goal_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.goal_id ;;
    description: "The goal ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the Organization that created the goal"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "hris user ID that created the goal"
  }

  dimension: visibility_type {
    type: string
    sql: ${TABLE}.visibility_slug ;;
    description: "Visibility Type"
  }

  dimension: goal_type {
    type: string
    sql: ${TABLE}.goal_type_slug ;;
    description: "The type of goal"
  }

  dimension: approved_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.approved_by_hris_organization_user_id ;;
    description: "The user ID that approved the goal"
  }

  dimension: rejected_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.rejected_by_hris_organization_user_id ;;
    description: "The user ID that rejected the goal"
  }

  dimension: marked_as_pending_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.marked_as_pending_by_hris_organization_user_id ;;
    description: "The user ID that marked the goal as pending"
  }

  dimension: goal_title {
    type: string
    sql: ${TABLE}.goal_title ;;
    description: "The goal title"
  }

  dimension: goal_path {
    type: string
    sql: ${TABLE}.goal_path ;;
    description: "The goal path"
  }

  dimension: should_sub_goals_inherit_visibility {
    type: yesno
    sql: ${TABLE}.should_sub_goals_inherit_visibility ;;
    description: "Boolean, if sub goals should inherit visibility flag"
  }

  dimension: richtext_description {
    type: string
    sql: ${TABLE}.richtext_description ;;
    description: "Text description of goal"
  }

  dimension: is_progress_tracking_disabled {
    type: yesno
    sql: ${TABLE}.is_progress_tracking_disabled ;;
    description: "Boolean, true if progress tracking is disabled"
  }

  dimension: goal_status_id {
    type: string
    sql: ${TABLE}.goal_status_id ;;
    description: "The goal status ID"
  }

  dimension_group: starts_at {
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
    sql: ${TABLE}.starts_at ;;
    description: "The timestamp when the goal started"
  }

  dimension_group: due_at {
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
    sql: ${TABLE}.due_at ;;
    description: "Goals due at timestamp"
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
    description: "Goals created at timestamp"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "The timestamp when the goal was approved"
  }

  dimension_group: rejected_at {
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
    sql: ${TABLE}.rejected_at ;;
    description: "Goal rejected at timestamp"
  }

  dimension_group: marked_as_pending_at {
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
    sql: ${TABLE}.marked_as_pending_at ;;
    description: "Timestamp when goal was marked as pending"
  }

  dimension_group: latest_updated_at {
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
    sql: ${TABLE}.latest_updated_at ;;
    description: "The goal updated at timestamp"
  }

  dimension: latest_goal_status {
    type: string
    sql: ${TABLE}.latest_goal_status ;;
    html:
    {% if value == 'completed' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'done' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'achieved' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'in progress' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% elsif value == 'stable / progress' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% elsif value == 'progressing' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% elsif value == 'doing' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% elsif value == 'on track' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    description: "Slugified version of the goal status label"
  }

  dimension: goal_approval_status {
    type: string
    sql: ${TABLE}.goal_approval_status ;;
    html:
    {% if value == 'approved' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'awaiting decision' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %};;
    description: "The latest approval status of the goal i.e. has it been approved or rejected"
  }

  dimension: goal_cycle_title {
    type: string
    sql: ${TABLE}.goal_cycle_title ;;
    description: "Title of the goal cycle"
  }

  dimension_group: goal_cycle_created_at {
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
    sql: ${TABLE}.goal_cycle_created_at ;;
    description: "The date the goal cycle was created"
  }

  dimension_group: goal_cycle_updated_at {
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
    sql: ${TABLE}.goal_cycle_updated_at ;;
    description: "Date when the goal cycle was last updated"
  }

  dimension: value {
    type: number
    sql: ${TABLE}.value ;;
    description: "Progress value"
  }

  dimension: normalized_value_percentage {
    type: number
    sql: ${TABLE}.normalized_value_percentage ;;
    description: "Normalized value percentage for the progress"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_goal_id {
    type: count_distinct
    sql: ${TABLE}.goal_id ;;
    description: "Count of unique identifier for the goal"
  }

}

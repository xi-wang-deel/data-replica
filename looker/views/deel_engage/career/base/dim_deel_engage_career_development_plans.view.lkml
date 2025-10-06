view: dim_deel_engage_career_development_plans {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_career_development_plans
   -- if prod -- analytics.engage.dim_deel_engage_career_development_plans
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:07/09/25;;
## Updated date:07/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: development_plan_id {
    type: string
    sql: ${TABLE}.development_plan_id ;;
    description: "ID of the associated development plan"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID associated with the development plan"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "Title of the development plan assigned to a specific user"
  }

  dimension: is_created_from_template {
    type: yesno
    sql: ${TABLE}.is_created_from_template ;;
    description: "Boolean indicating if the development plan was created from a template."
  }

  dimension: development_plan_template_id {
    type: string
    sql: ${TABLE}.development_plan_template_id ;;
    description: "Development plan template ID associated with the development plan"
  }

  dimension: template_created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.template_created_by_hris_organization_user_id ;;
    description: "ID of the user who created the template"
  }

  dimension_group: start_date {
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
    sql: ${TABLE}.start_date ;;
    description: "Start date of the development plan"
  }

  dimension_group: end_date {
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
    sql: ${TABLE}.end_date ;;
    description: "End date of the development plan"
  }

##################
#---MEASURES---#
##################

  measure: count_development_plans {
    type: count_distinct
    sql: ${TABLE}.development_plan_id ;;
    description: "Count of IDs of the associated development plan"
  }

  measure: count_organization_id {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count of Organization ID associated with the development plan"
  }


#}

}

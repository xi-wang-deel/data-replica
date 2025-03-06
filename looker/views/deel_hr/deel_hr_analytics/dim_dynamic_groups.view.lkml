view: dim_dynamic_groups {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.dim_dynamic_groups
   -- if prod -- analytics.deel_hr.dim_dynamic_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:03/05/25;;
## Updated date:03/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: dynamic_group_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.dynamic_group_id ;;
    description: "PK of the table"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: dql_query_id {
    type: string
    sql: ${TABLE}.dql_query_id ;;
    description: "FK to dql_queries"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of the group"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Name of the group"
  }

  dimension: is_first_organization_dynamic_group {
    type: yesno
    sql: ${TABLE}.is_first_organization_dynamic_group ;;
    description: "Whether the dynamic group is the first created by the org"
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
    description: ""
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
    description: ""
  }

#}

  measure: count {
    type: count
  }
}

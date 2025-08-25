view: fact_custom_widgets {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_custom_widgets
   -- if prod -- analytics.onboarding.fact_custom_widgets
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:08/22/25;;
## Updated date:08/22/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: number
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: custom_widget_id {
    type: string
    sql: ${TABLE}.custom_widget_id ;;
    description: "References the associated Custom Widget"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Reference to public.profile(id)"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Custom widget organization"
  }

  dimension: position {
    type: string
    sql: ${TABLE}.position ;;
    description: "Widget position"
  }

  dimension: widget_order {
    type: number
    sql: ${TABLE}.widget_order ;;
    description: "Widget order position"
  }

  dimension: mobile_order {
    type: number
    sql: ${TABLE}.mobile_order ;;
    description: "Widget order position for mobile layout"
  }

  dimension: is_installed {
    type: yesno
    sql: ${TABLE}.is_installed ;;
    description: "Widget installed"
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
    description: "Date when the record was created"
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
    description: "Date when the record was updated"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Date when entry was soft deleted"
  }

#}

}

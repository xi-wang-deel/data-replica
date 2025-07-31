view: dim_custom_widgets {
  sql_table_name: 
   -- if dev -- dev_analytics.onboarding.dim_custom_widgets
   -- if prod -- analytics.onboarding.dim_custom_widgets
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:07/30/25;;
## Updated date:07/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: custom_widget_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.custom_widget_id ;;
    description: "The custom widget id"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Custom widget organization"
  }

  dimension: widget_name {
    type: string
    sql: ${TABLE}.widget_name ;;
    description: "Custom widget title"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Custom widget optional description"
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}.is_enabled ;;
    description: "Value to check if the widget is visible or not"
  }

  dimension: is_global {
    type: yesno
    sql: ${TABLE}.is_global ;;
    description: "Value to check if the widget will be included on all orgs and new created ones"
  }

  dimension: workers_only {
    type: yesno
    sql: ${TABLE}.workers_only ;;
    description: "Flag to check if the widget target audience is workers only"
  }

  dimension: is_entity_specific {
    type: yesno
    sql: ${TABLE}.is_entity_specific ;;
    description: "Flag indicating if custom widget is linked to a specific legal entity"
  }

  dimension: custom_widget_legal_entities {
    type: string
    sql: ${TABLE}.custom_widget_legal_entities ;;
    description: "Array containing list of linked legal entities"
  }

  dimension: has_links {
    type: yesno
    sql: ${TABLE}.has_links ;;
    description: "Flag indicating if custom widget has links"
  }

  dimension: custom_widget_links {
    type: string
    sql: ${TABLE}.custom_widget_links ;;
    description: "Flag indicating if custom widget has links"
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
    description: "sDate when the record was updated"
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

  dimension: created_by_user_id {
    type: string
    sql: ${TABLE}.created_by_user_id ;;
    description: "User that created the record"
  }

#}

}
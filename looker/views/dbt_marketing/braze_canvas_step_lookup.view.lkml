view: braze_canvas_step_lookup {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.braze_canvas_step_names
    -- if prod -- analytics.dbt_marketing.braze_canvas_step_names
    ;;

##################
#---DIMENSIONS---#
##################

#{

  dimension: canvas_step_id {
    type: string
    sql: ${TABLE}.canvas_step_id ;;
    description: "API ID of the canvas step an event belongs to. A canvas step can be thought of as a sub-action of a campaign"
  }

  dimension: canvas_step_name {
    type: string
    sql: ${TABLE}.canvas_step_name ;;
    description: "Name of the campaign"
  }

#}

}

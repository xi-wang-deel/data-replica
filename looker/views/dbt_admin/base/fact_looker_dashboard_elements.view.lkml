view: fact_looker_dashboard_elements {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_admin.fact_looker_dashboard_elements
   -- if prod -- analytics.dbt_admin.fact_looker_dashboard_elements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/12/24;;
## Updated date:06/12/24;;
## Description:' This model contains information about the visuals used in each Looker dashboards. ';;

#}



##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "Table Primary Key"
  }

    dimension: dashboard_id {
      hidden: yes
      type: string
      sql: ${TABLE}.dashboard_id ;;
      description: "The ID of the dashboard to which the element belongs."
    }

    dimension: dashboard_element_id {
      hidden: yes
      type: number
      sql: ${TABLE}.dashboard_element_id ;;
      description: "The unique ID of the dashboard element."
    }

    dimension: look_id {
      type: number
      sql: ${TABLE}.look_id ;;
      description: "The ID of the Look associated with the dashboard element."
    }

    dimension: element_title {
      type: string
      sql: ${TABLE}.element_title ;;
      html: <a href="https://deel.cloud.looker.com/dashboards/{{ dashboard_id._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
      description: "The title of the dashboard element."
    }

    dimension: element_note_text {
      type: string
      sql: ${TABLE}.element_note_text ;;
      description: "The text of the note on the dashboard element."
    }

    dimension: element_note_state {
      type: string
      sql: ${TABLE}.element_note_state ;;
      description: "The state of the note on the dashboard element."
    }

    dimension: element_note_display_location {
      type: string
      sql: ${TABLE}.element_note_display_location ;;
      description: "The display location of the note on the dashboard element."
    }

#}


}

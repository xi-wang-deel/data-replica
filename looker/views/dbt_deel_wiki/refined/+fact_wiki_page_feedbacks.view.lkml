include: "/looker/views/dbt_deel_wiki/base/fact_wiki_page_feedbacks.view.lkml"


view: +fact_wiki_page_feedbacks {


## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended wiki pages feedbacks view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [page_id, fact_wiki_pages.page_title, fact_wiki_pages.owner_group_name, fact_wiki_pages.owner_name, page_feedback_submitter_name, feedback_submitter.user_department , page_feedback_rating, page_feedback, feedback_resolution, feedback_status, page_feedback_created_at_date ]
  }

#}

#######################
#------PARAMETERS-----#
#######################

#{

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_feedback_created_at {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${page_feedback_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${page_feedback_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${page_feedback_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${page_feedback_created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field created_at. Insert the Timeframe Aggregation Filter to make it work"

  }

#}

##################
#---DIMENSIONS---#
##################

#{


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    filters: [page_feedback_rating: ">=0"]
    drill_fields: [detail*]
  }


  measure: average_total_user_page_views {
    label: "Average User Rating Score"
    group_label: "Rating Score"
    type: average
    sql: ${page_feedback_rating};;
    value_format: "0.00"
    filters: [page_feedback_rating: ">=0"]
    description: "Average aggregated page feedbacks ratings"
  }

#}



}

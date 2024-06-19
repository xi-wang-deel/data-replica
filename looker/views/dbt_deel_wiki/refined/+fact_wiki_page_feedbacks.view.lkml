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
    label: "Date Aggregation"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Date, Week, Month, etc)"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_feedback_created_at {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the User Last View occurred"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${page_feedback_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${page_feedback_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${page_feedback_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${page_feedback_created_at_quarter})
    END ;;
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
    type: average
    sql: ${page_feedback_rating};;
    value_format: "0.00"
    filters: [page_feedback_rating: ">=0"]
    description: "Average aggregated page feedbacks ratings"
  }

#}



}

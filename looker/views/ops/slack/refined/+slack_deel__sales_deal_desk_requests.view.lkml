include: "../base/slack_deel__sales_deal_desk_requests.view.lkml"

view: +slack_deel__sales_deal_desk_requests {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:10/28/24;;
## Updated date:10/28/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, created_at_time, requester_email, manager_email, request_type, request_region, request_segment, salesforce_opportunity_link, dealhub_quote_link, organization_admin_link, was_sop_reviewed, request_description, expected_outcome, problem_statement
    ]
  }

#}

##################
#---PARAMETERS---#
##################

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

  dimension: dynamic_timeframe_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field Created_At. Insert the Timeframe Aggregation Filter to make it work"
  }

  dimension: dynamic_timeframe_resolution_rating {
    label: "Rating Submitted Dynamic Timeframe"
    group_label: "4 - Resolution Details"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${resolution_rating_submitted_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${resolution_rating_submitted_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${resolution_rating_submitted_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${resolution_rating_submitted_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes aggregation for Resolution Rating Submitted At. Insert the Timeframe Aggregation Filter to make it work"
  }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{

  dimension: resolution_rating_tier {
    label: "Resolution Rating Tier"
    group_label: "4 - Resolution Details"
    type: string
    case: {
      when: {
        sql: ${resolution_rating} <= 2 ;;
        label: "Low"
      }
      when: {
        sql: ${resolution_rating} = 3 ;;
        label: "Medium"
      }
      when: {
        sql: ${resolution_rating} >= 4 ;;
        label: "High"
      }
      else: "Not Rated"
    }
    description: "Categorized resolution rating: Low (1-2), Medium (3), High (4-5), or Not Rated"
  }

  dimension: is_rated {
    label: "Is Rated"
    group_label: "4 - Resolution Details"
    type: yesno
    sql: ${resolution_rating} IS NOT NULL ;;
    description: "Indicates whether the request has received a satisfaction rating"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_rated_requests {
    label: "Count of Rated Requests"
    group_label: "4 - Resolution Details"
    type: count
    filters: [is_rated: "yes"]
    drill_fields: [detail*, resolution_rating, resolution_agent_name, resolution_rating_submitted_by_email]
    description: "Count of requests that have received a satisfaction rating"
  }

  measure: percent_rated_requests {
    label: "% of Rated Requests"
    group_label: "4 - Resolution Details"
    type: number
    value_format_name: percent_1
    sql: ${count_rated_requests} / NULLIF(${count}, 0) ;;
    description: "Percentage of requests that have received a satisfaction rating"
  }

  measure: average_resolution_rating {
    label: "Average Resolution Rating"
    group_label: "4 - Resolution Details"
    type: average
    value_format_name: decimal_1
    sql: ${resolution_rating} ;;
    description: "Average satisfaction rating across all rated requests"
  }

#}



   }

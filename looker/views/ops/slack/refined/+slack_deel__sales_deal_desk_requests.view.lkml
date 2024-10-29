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
    fields: [channel_message_id, created_at_time, requester_email, manager_email, request_type, request_region, request_segment, salesforce_opportunity_link, dealhub_quote_link, organization_admin_link, was_sop_reviewed, request_description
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

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{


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



#}



   }

 include: "../base/slack_deel__centralized_payroll_reporting.view.lkml"

  view: +slack_deel__centralized_payroll_reporting {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/24;;
## Updated date:12/14/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

    set: detail {
      fields: [submission_id, reporting_week_week, reporting_created_at_date, country_name, is_reporting_submission_late, is_any_delta_above_threshold, total_cases_delta_above_threshold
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
   group_label: "0 - Created At Timeframes"
   type: string
   sql:
       CASE
       WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${reporting_created_at_date})
       WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${reporting_created_at_week})
       WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${reporting_created_at_month})
       WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${reporting_created_at_quarter})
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

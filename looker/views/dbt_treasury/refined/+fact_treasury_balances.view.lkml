include: "/looker/views/dbt_treasury/base/fact_treasury_balances.view.lkml"

view: +fact_treasury_balances {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-26
## Updated date: 2024-01-26


##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "Dynamic time frame to change between date, week, month and quarter"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: created_dynamic_timeframe {
    type: string
    sql:
      CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
      END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}

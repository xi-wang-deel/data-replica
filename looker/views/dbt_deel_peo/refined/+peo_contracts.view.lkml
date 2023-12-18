include: "/looker/views/dbt_deel_peo/base/peo_contracts.view.lkml"
view: +peo_contracts {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/25/23;;
## Updated date:10/25/23;;
## Description: This is refined view for PEO contracts model.


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      deel_contract_id,
      deel_contract_oid,
      admin_dash_link,
      admin_contract_status,
      prism_contract_status
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_created {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - created date."
  }

  dimension: dynamic_timeframe_peo_start {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${peo_start_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${peo_start_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${peo_start_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - PEO start date."
  }

  dimension: start_date_in_past_or_future {
    type: string
    group_label: "Contract details"
    sql:
      case
        when ${peo_start_date} > current_date() THEN 'future'
        when ${peo_start_date} <= current_date() THEN 'past or today'
      end ;;
    description: "Dimension indicates if expected PEO start date is in the future or in the past or today."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_peo_contracts {
    type: count_distinct
    label: "Count PEO contracts"
    sql: ${deel_contract_id} ;;
    drill_fields: [detail*]
    description: "Count PEO contracts"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

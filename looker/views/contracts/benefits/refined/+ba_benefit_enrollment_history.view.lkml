include: "../base/ba_benefit_enrollment_history.view.lkml"
view: +ba_benefit_enrollment_history {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:03/07/2024;;
## Updated date:03/07/2024;;
## Description: This is refined view for benefits history model.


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
      contract_oid,
      country,
      benefit_type,
      benefit_provider_name,
      status,
      observed_month,
      currency,
      total_period_contribution,
      total_period_contribution_usd,
      premium_percent,
      revenue_share_amount,
      revenue_share_amount_usd
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  measure: count_offered_contracts {
    label: "Count offered contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [is_offered: "Yes", is_active: "Yes"]
    description: "Count distinct contracts with offered benefits"
    drill_fields: [detail*]
  }

  measure: count_enrolled {
    label: "Count enrolled"
    type: count
    filters: [status: "ENROLLED"]
    description: "Count enrolled benefits"
    drill_fields: [detail*]
  }

  measure: count_contracts_enrolled {
    label: "Count enrolled contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [status: "ENROLLED"]
    description: "Count contracts with at least 1 benefit enrolled"
    drill_fields: [detail*]
  }

  measure: sum_revenue_share_amount_usd {
    label: "Sum expected revenue share USD"
    type: sum
    sql: ${revenue_share_amount_usd} ;;
    filters: [status: "ENROLLED"]
    value_format_name: currency_value_format
    description: "Sum expected revenue share from contracts exnrolled to a benefit"
    drill_fields: [detail*]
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

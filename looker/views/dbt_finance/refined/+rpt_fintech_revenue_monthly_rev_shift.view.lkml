include: "/looker/views/dbt_finance/base/rpt_fintech_revenue_monthly_rev_shift.view.lkml"
view: +rpt_fintech_revenue_monthly_rev_shift {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:09/04/24;;
## Updated date:09/04/24;;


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
  dimension: month_filter {
    type: string
    sql: substr(${ref_month}, 0, 7) ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_amount_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${amount_usd} ;;
    description: "Sum amount_usd"
  }
  measure: total_fx_payin_spread_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${fx_payin_spread_usd} ;;
    description: "Sum fx_payin_spread_usd"
  }

  measure: net_amount_usd {
    type: sum
    value_format_name: decimal_2
    sql:
      case
        when ${type} = 'issued' and ${revenue_shift_type} = 'Revenue shift' then ${amount_usd} * -1
        else ${amount_usd}
      end
        ;;
    description: "Sum amount_usd"
  }
  measure: net_fx_payin_spread_usd {
    type: sum
    value_format_name: decimal_2
    sql:
      case
        when ${type} = 'issued' and ${revenue_shift_type} = 'Revenue shift' then ${fx_payin_spread_usd} * -1
        else ${fx_payin_spread_usd}
      end ;;
    description: "Sum fx_payin_spread_usd"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

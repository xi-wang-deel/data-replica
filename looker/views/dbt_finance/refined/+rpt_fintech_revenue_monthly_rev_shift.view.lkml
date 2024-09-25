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

  dimension: is_revenue_shift {
    type: yesno
    group_label: " Boolean"
    description: "revenue_shift_type = 'Revenue shift'"
    sql: ${revenue_shift_type} = 'Revenue shift' ;;
  }

  dimension: shift_amount_usd {
    type: number
    hidden: yes
    description: "Used to calculate the net amount, calculate the issued shift as negative"
    sql:
      case
        when ${type} = 'issued' then ${amount_usd} * -1
        else ${amount_usd}
      end
    ;;
  }

  dimension: shift_fx_payin_spread_usd {
    type: number
    hidden: yes
    description: "Used to calculate the net amount, calculate the issued shift as negative"
    sql:
      case
        when ${type} = 'issued' then ${fx_payin_spread_usd} * -1
        else ${fx_payin_spread_usd}
      end
    ;;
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
  measure: net_amount_usd {
    type: sum
    value_format_name: decimal_2
    sql: ${shift_amount_usd};;
    description: "Sum amount_usd"
  }
  measure: total_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD"
    value_format_name: currency_value_format
    sql: ${fx_payin_spread_usd} ;;
    description: "Sum fx_payin_spread_usd"
  }
  measure: total_paid_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Paid)"
    value_format_name: currency_value_format
    sql: iff(${type} = 'paid', ${fx_payin_spread_usd}, 0);;
    description: "Sum fx_payin_spread_usd, where  type = 'paid' "
  }
  measure: net_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Net)"
    value_format_name: decimal_2
    sql: ${shift_fx_payin_spread_usd};;
    filters: [is_revenue_shift: "Yes"]
    description: "Sum fx_payin_spread_usd, where is_revenue_shift = Yes"
  }
  measure: pct_net_fx_payin_spread_usd {
    type: number
    label: "% FX Pay-in spread USD (net / total)"
    group_label: "FX pay-in spread USD"
    value_format_name: percent_2
    sql: div0(${net_fx_payin_spread_usd}, ${total_paid_fx_payin_spread_usd});;
    description: "net_fx_payin_spread_usd / total_fx_payin_spread_usd"
  }

  measure: shift_from_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Issued | Shifted)"
    value_format_name: decimal_2
    sql: iff(${type} = 'issued' and ${is_revenue_shift} = 'Yes', ${shift_fx_payin_spread_usd}, 0);;
    description: "Sum amount_usd, where type = 'issued' and is_revenue_shift = Yes"
  }

  measure: paid_at_fx_payin_spread_usd {
    type: sum
    group_label: "FX pay-in spread USD"
    label: "FX Pay-in spread USD (Paid | Shifted)"
    value_format_name: decimal_2
    sql: iff(${type} = 'paid' and ${is_revenue_shift} = 'Yes', ${shift_fx_payin_spread_usd}, 0);;
    description: "Sum amount_usd, where type = 'paid' and is_revenue_shift = Yes"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

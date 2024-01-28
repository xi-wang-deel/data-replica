include: "/looker/views/reporting/base/rpt_currency_balance_daily.view.lkml"
view: +rpt_currency_balance_daily {


##################
#---VIEW ADMIN---#
##################

## Owner:'Bohdan Karasov';;
## Created date: 01/26/24;;
## Updated date: 01/26/24;;
## Description: Mart table for tracking clients currency balances daily. Each row is the currency end of day balance. The main goal of this table is to calculate projected balance revenue to assess Pay-Ins 2024 Q1 O1KR2.;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [currency
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_projected_interest_revenue_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${projected_interest_revenue_usd} ;;
    description: "Sum of the net daily notional pool interest earned"
    drill_fields: [detail*]
  }

  measure: sum_eod_balance_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${projected_interest_revenue_usd} ;;
    description: "Sum of closing EOD balances in USD"
    drill_fields: [detail*]
  }

  measure: sum_eod_net_position_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${projected_interest_revenue_usd} ;;
    description: "Sum of тet amount of incoming and outgoing transactions in USD"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

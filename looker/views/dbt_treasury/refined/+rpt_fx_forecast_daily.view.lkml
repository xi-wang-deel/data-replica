include: "/looker/views/dbt_treasury/base/rpt_fx_forecast_daily.view.lkml"

view: +rpt_fx_forecast_daily {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2024-09-19


##################
#---PARAMETERS---#
##################

#{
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
#}

#################
#--- MEASURES ---#
#################

#{
  measure: fx_forecast_outgoing_amount_usd {
    label: "Fx Forecast Outgoing Amount USD"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_outgoing_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast total amount outgoing from for the given currency."
  }

  measure: fx_forecast_incoming_amount_usd {
    label: "Fx Forecast Incoming Amount USD"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_incoming_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast total amount incoming from for the given currency."
  }

  measure: fx_forecast_amount_usd {
    label: "Fx Forecast Amount USD"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast total amount (incoming - outgoing) from for the given currency."
  }

  measure: fx_fact_outgoing_amount_usd {
    label: "Fx Fact Outgoing Amount USD"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_outgoing_amount_usd ;;
    value_format_name: currency_value_format
    description: "Factual total amount outgoing from for the given currency."
  }

  measure: fx_fact_incoming_amount_usd {
    label: "Fx Fact Incoming Amount USD"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_incoming_amount_usd ;;
    value_format_name: currency_value_format
    description: "Factual total amount incoming from for the given currency."
  }

  measure: fx_fact_amount_usd {
    type: sum
    label: "Fx Fact Amount USD"
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Factual total amount (incoming - outgoing) from for the given currency."
  }

  measure: cash_pooling_balance_usd {
    type: sum
    label: "Cash Pooling Balance USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_balance_usd ;;
    value_format_name: currency_value_format
    description: "Balance for this day for the cash pooling accounts linked to this currency."
  }

  measure: fx_forecast_outgoing_amount_lc {
    label: "Fx Forecast Outgoing Amount LC"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_outgoing_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast total amount outgoing from for the given currency."
  }

  measure: fx_forecast_incoming_amount_lc {
    label: "Fx Forecast Incoming Amount LC"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_incoming_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast total amount incoming from for the given currency."
  }

  measure: fx_forecast_amount_lc {
    label: "Fx Forecast Amount LC"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast total amount (incoming - outgoing) from for the given currency."
  }

  measure: fx_fact_outgoing_amount_lc {
    label: "Fx Fact Outgoing Amount LC"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_outgoing_amount_lc ;;
    value_format_name: currency_value_format
    description: "Factual total amount outgoing from for the given currency."
  }

  measure: fx_fact_incoming_amount_lc {
    label: "Fx Fact Incoming Amount LC"
    type: sum
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_incoming_amount_lc ;;
    value_format_name: currency_value_format
    description: "Factual total amount incoming from for the given currency."
  }

  measure: fx_fact_amount_lc {
    type: sum
    label: "Fx Fact Amount LC"
    group_label: "Forecast"
    sql: ${TABLE}.fx_fact_amount_lc ;;
    value_format_name: currency_value_format
    description: "Factual total amount (incoming - outgoing) from for the given currency."
  }

  measure: fx_forecast_rolling_amount_usd {
    type: sum
    label: "Fx Forecast Rolling Amount USD"
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_rolling_amount_usd ;;
    value_format_name: currency_value_format
    description: "Rolling sum of fx forecast from starting from last day of balance available in USD."
  }

  measure: fx_forecast_rolling_amount_lc {
    type: sum
    label: "Fx Forecast Rolling Amount LC"
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_rolling_amount_lc ;;
    value_format_name: currency_value_format
    description: "Rolling sum of fx forecast from starting from last day of balance available in LC."
  }

  measure: fx_forecast_balance_amount_usd {
    type: sum
    label: "Fx Forecast Balance Amount Amount USD"
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_balance_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecasted balance for the upcoming days computed as balance + incoming - outgoing for a given currency in USD."
  }

  measure: fx_forecast_balance_amount_lc {
    type: sum
    label: "Fx Forecast Balance Amount Amount LC"
    group_label: "Forecast"
    sql: ${TABLE}.fx_forecast_balance_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecasted balance for the upcoming days computed as balance + incoming - outgoing for a given currency in LC."
  }

  measure: cash_pooling_balance_previous_day_usd {
    type: sum
    label: "Cash Pooling Balance Previous Day USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_balance_previous_day_usd ;;
    value_format_name: currency_value_format
    description: "Balance from previous day for the cash pooling accounts linked to this currency."
  }

  measure: cash_polling_balance_dod_diff_usd {
    type: sum
    label: "Cash Pooling Balance DoD USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_polling_balance_dod_diff_usd ;;
    value_format_name: currency_value_format
    description: "DoD balance difference between date and date - 1 for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_outgoing_transaction_amount_usd {
    type: sum
    label: "Cash Pooling Outgoing Transaction Amount USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_outgoing_transaction_amount_usd ;;
    value_format_name: currency_value_format
    description: "Sum of outgoing transaction for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_incoming_transaction_amount_usd {
    type: sum
    label: "Cash Pooling Incoming Transaction Amount USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_incoming_transaction_amount_usd ;;
    value_format_name: currency_value_format
    description: "Sum of incoming transaction for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_transaction_amount_usd {
    type: sum
    label: "Cash Pooling Transaction Amount USD"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_transaction_amount_usd ;;
    value_format_name: currency_value_format
    description: "Sum of incoming & outgoing transaction for the cash pooling accounts linked to this currency."
  }
  measure: cash_pooling_balance_previous_day_lc {
    type: sum
    label: "Cash Pooling Balance Previous Day LC"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_balance_previous_day_lc ;;
    value_format_name: currency_value_format
    description: "Balance from previous day for the cash pooling accounts linked to this currency."
  }

  measure: cash_polling_balance_dod_diff_lc {
    type: sum
    label: "Cash Pooling Balance DoD LC"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_polling_balance_dod_diff_lc ;;
    value_format_name: currency_value_format
    description: "DoD balance difference between date and date - 1 for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_outgoing_transaction_amount_lc {
    type: sum
    label: "Cash Pooling Outgoing Transaction Amount LC"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_outgoing_transaction_amount_lc ;;
    value_format_name: currency_value_format
    description: "Sum of outgoing transaction for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_incoming_transaction_amount_lc {
    type: sum
    label: "Cash Pooling Incoming Transaction Amount LC"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_incoming_transaction_amount_lc ;;
    value_format_name: currency_value_format
    description: "Sum of incoming transaction for the cash pooling accounts linked to this currency."
  }

  measure: cash_pooling_transaction_amount_lc {
    type: sum
    label: "Cash Pooling Transaction Amount LC"
    group_label: "Cash Pooling Accounts"
    sql: ${TABLE}.cash_pooling_transaction_amount_lc ;;
    value_format_name: currency_value_format
    description: "Sum of incoming & outgoing transaction for the cash pooling accounts linked to this currency."
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

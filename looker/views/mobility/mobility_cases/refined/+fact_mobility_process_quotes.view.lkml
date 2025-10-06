include: "../base/fact_mobility_process_quotes.view.lkml"
view: +fact_mobility_process_quotes {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [quote_id,
            status,
            is_processed,
            is_invoice_paid,
            invoice_amount_usd,
            paid_at_raw,
            process_id,
            created_at_date]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: minutes_to_approve {
    type: number
    sql: datediff('minutes', ${created_at_raw}, ${approved_at_raw}) ;;
    description: "Minutes it took the client to approve the quote"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_paid_quotes {
    type: count_distinct
    sql: case when ${is_invoice_paid} then ${quote_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of quotes that have been paid"
  }

  measure: number_approved_quotes {
    type: count_distinct
    sql: case when ${is_approved} then ${quote_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of quotes that have been approved"
  }

  measure: number_processed_quotes {
    type: count_distinct
    sql: case when ${is_processed} then ${quote_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of quotes that have been paid"
  }

  measure: avg_hours_to_pay {
    type: average
    sql: ${minutes_to_pay} / 60 ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of hours it took for the client to pay for the invoice"
  }

  measure: avg_hours_to_process {
    type: average
    sql: ${minutes_to_process} / 60 ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of hours it took for the quote to be processed"
  }

  measure: avg_hours_to_approved {
    type: average
    sql: ${minutes_to_approve} / 60 ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of hours it took for the quote to be approved"
  }

  measure: total_invoiced_amount_usd {
    type: sum
    sql: ${invoice_amount_usd} ;;
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
    description: "Average number of hours it took for the quote to be processed"
  }

  measure: total_paid_amount_usd {
    type: sum
    sql: case when ${is_invoice_paid} then ${invoice_amount_usd} end ;;
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
    description: "Average number of hours it took for the quote to be processed"
  }

}

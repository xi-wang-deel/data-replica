view: treasury_vendor_bills {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.treasury_vendor_bills
   -- if prod -- analytics.treasury.treasury_vendor_bills
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:04/14/25;;
## Updated date:04/14/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: vendor_bill_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.vendor_bill_id ;;
    description: "Unique identifier for the Vendor Bill"
  }

  dimension: netsuite_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.netsuite_id ;;
    description: "ID of entity on NetSuite"
  }

  dimension: vendor_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.vendor_id ;;
    description: "Reference to Vendor"
  }

  dimension: vendor_payment_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.vendor_payment_id ;;
    description: "Reference to Vendor Payment"
  }

  dimension: deel_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_legal_entity_id ;;
    description: "Reference to Deel Legal Entity linked to Vendor Bill"
  }

  dimension: creator_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Id of the creator of the bill"
  }

  dimension: reviewer_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.reviewer_id ;;
    description: "Id of the reviewer of the bill"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the Vendor"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the Vendor Bill"
  }

  dimension: memo {
    type: string
    sql: ${TABLE}.memo ;;
    description: "Memo of the Vendor Bill"
  }

  dimension: reference {
    type: string
    sql: ${TABLE}.reference ;;
    description: "Reference of the Vendor Bill - usually the invoice number"
  }

  dimension: amount_total {
    type: number
    sql: ${TABLE}.amount_total ;;
    description: "Total amount that should be paid for this Vendor Bill."
  }

  dimension: exchange_rate {
    type: number
    sql: ${TABLE}.exchange_rate ;;
    description: "Total exchange rate for Vendor Bill."
  }

  dimension: is_synced_from_netsuite {
    type: yesno
    sql: ${TABLE}.is_synced_from_netsuite ;;
    description: "Indicates the bills was synced from netsuite (creator_id null)"
  }

  dimension_group: due {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.due_date ;;
    description: "Due Date of the Vendor Bill"
  }

  dimension: posting_period {
    type: date
    sql: ${TABLE}.posting_period ;;
    description: "Posting period"
  }

  dimension_group: issued {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.issued_at ;;
    description: "Issued Date of the Vendor Bill"
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: reviewed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reviewed_at ;;
    description: "Timestamp of the review"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

}

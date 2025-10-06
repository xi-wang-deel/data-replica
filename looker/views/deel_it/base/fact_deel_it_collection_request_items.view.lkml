view: fact_deel_it_collection_request_items {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_collection_request_items
   -- if prod -- analytics.deel_it.fact_deel_it_collection_request_items
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Item level detail for collection requests - what are the items to be collected. Especially useful when the items may be collected in more than one shipment or if the collection is expected to be incomplete.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: assignment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details](https://admin.app.hofy.com/assignments/all/assignment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assignment_id ;;
    description: "ID of the assignment for this collection. Null until the collection is approved."
  }

  dimension: collection_request_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.collection_request_id ;;
    description: "The overarching collection request of which this is one line item"
  }

  dimension: collection_request_items_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.collection_request_items_id ;;
    description: "The primary key for this table"
  }

  dimension: shipment_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details](https://admin.app.hofy.com/shipments/all/shipment/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.shipment_id ;;
    description: "The ID for the shipment to collect this item once its been created"
  }

  dimension: cardboard_box_packaging_status {
    type: string
    group_label: "Package"
    sql: ${TABLE}.cardboard_box_packaging_status ;;
    description: "Whether the user still has the shipping box the item came in. We usually ship items inside a big brown box."
  }

  dimension: form_set_at_times {
    type: string
    group_label: "Form"
    sql: ${TABLE}.form_set_at_times ;;
    description: "Timestamps for when we've sent the colection info request form to the user"
  }

  dimension: manufacturer_packaging_status {
    type: string
    group_label: "Package"
    sql: ${TABLE}.manufacturer_packaging_status ;;
    description: "Whether the user still has the manufacturers box the item came in."
  }

  dimension: missing_item {
    type: yesno
    group_label: "Package"
    sql: ${TABLE}.missing_item ;;
    description: "Whether this item is missing"
  }

  dimension: packaging_tracking_link {
    type: string
    group_label: "Package"
    sql: ${TABLE}.packaging_tracking_link ;;
    description: "Tracking link e.g. DPD tracking page link for the collection"
  }

  dimension: packaging_tracking_reference {
    type: string
    group_label: "Package"
    sql: ${TABLE}.packaging_tracking_reference ;;
    description: "Tracking link e.g. DPD tracking page link for the packaging. We sometimes send extra packaging to the user if they no longer have it, so we need to track that packaging to ensure it arrived before we try to collect the item."
  }

  dimension: shipment_labels_status {
    type: string
    group_label: "Package"
    sql: ${TABLE}.shipment_labels_status ;;
    description: "When we have to post shipment labels to the customer we track their status"
  }

  dimension: form_sent_count {
    type: string
    group_label: "Form"
    sql: ${TABLE}.form_sent_count ;;
    description: "How many times we've sent the collection info request form to the user"
  }

  dimension: number_of_parcels_to_collect {
    type: number
    group_label: "Package"
    sql: ${TABLE}.number_of_parcels_to_collect ;;
    description: "The number of parcels to collect for all items in this request"
  }

  dimension: disabled {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.disabled ;;
    description: "System field"
  }

  dimension_group: packaging_sent_to_user_date {
    type: time
    label: "Package sent to user "
    group_label: "Package"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.packaging_sent_to_user_date ;;
    description: "Date when we sent new packaging to the user so they could box up the order ready for collection."
  }

  dimension_group: shipment_completed_on {
    type: time
    label: "Shipment Completed "
    group_label: "Shipment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shipment_completed_on ;;
    description: "When the collected item arrives back at our warehouse."
  }

#}

}


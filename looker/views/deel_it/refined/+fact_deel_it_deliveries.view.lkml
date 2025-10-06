include: "../base/fact_deel_it_deliveries.view.lkml"

view: +fact_deel_it_deliveries {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_deliveries view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  set: detail {
    fields: [
      shipment_public_id_link,
      assignment_public_id,
      product_category,
      order_date_date,
      was_valid_otd_assignment,
      was_on_time_delivery,
      shipment_public_id,
      latest_delivery_on_date,
      delivered_on_date,
      warehouse_id,
      to_country,
      to_country_is_core,
      shipment_type,
      assignment_notes
      ]
  }
  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{
  # Add parameters as needed
  #}

  ##################
  # ---DIMENSIONS---#
  ##################

  #{
  dimension: shipment_public_id_link {
    type: string
    sql:  CONCAT('www.admin.app.hofy.com/assignments/all?isPending=false&search=', ${shipment_public_id}) ;;
    link: {
      label:"Link to Shipment"
      url:"https://admin.app.hofy.com/assignments/all?isPending=false&search={{shipment_public_id}}"
      }
  }



  #}

  ##################
  # ----MEASURES----#
  ##################

  #{

  measure: avg_on_time_delivery {
    label: "Average On Time Delivery"
    group_label: "OTD Metrics"
    type: average
    sql: case when ${was_on_time_delivery} = 'yes' then 1 else 0 end ;;
    filters: [was_valid_otd_assignment: "yes"]
    drill_fields: [detail*]
    description: "The average number of deliveries that were on time. Only applicable to deliveries where it is a valid on-time-delivery assignment"
    value_format_name: percent_2
  }

  measure: count_deliveries {
    label: "Count Deliveries"
    type: count_distinct
    sql: ${assignment_id};;
    filters: [was_valid_otd_assignment: "yes"]
    description: "Counts the number of deliveries based on the assignment ID"
    drill_fields: [detail*]
    value_format_name: decimal_0
  }

  measure: count_not_on_time_deliveries{
    label: "Count Not On Time Deliveries"
    type: count_distinct
    sql: ${assignment_id};;
    filters: [was_on_time_delivery: "no",
      was_valid_otd_assignment: "yes"]
    drill_fields: [detail*]
    description: "The number of deliveries that were not on time,based on the assignment ID. Only applicable to deliveries where it is a valid on-time-delivery assignment"
    value_format_name: decimal_0
  }

  measure: count_on_time_deliveries {
    label: "Count On Time Deliveries"
    type: count_distinct
    sql: ${assignment_id};;
    filters: [was_on_time_delivery: "yes",
      was_valid_otd_assignment: "yes"]
    drill_fields: [detail*]
    description: "The number of deliveries that were on time, based on the assignment ID. Only applicable to deliveries where it is a valid on-time-delivery assignment"
    value_format_name: decimal_0
  }

  measure: median_working_days {
    label: "Median Delivery Elapsed Working Days"
    type: median
    sql: ${delivery_elapsed_working_days};;
    drill_fields: [detail*]
    description: "Median number of working days elapsed between the order being placed and the item being delivered"
    value_format_name: decimal_0
  }

  measure: seventy_fifth_percentile_working_days {
    label: "75th Percentile Delivery Elapsed Working Days"
    type: percentile
    percentile: 75
    sql: ${delivery_elapsed_working_days};;
    drill_fields: [detail*]
    description: "75th percentile of working days elapsed between the order being placed and the item being delivered"
    value_format_name: decimal_0
  }

  measure: ninetieth_percentile_working_days {
    label: "90th Percentile Delivery Elapsed Working Days"
    type: percentile
    percentile: 90
    sql: ${delivery_elapsed_working_days};;
    drill_fields: [detail*]
    description: "90th percentile of working days elapsed between the order being placed and the item being delivered"
    value_format_name: decimal_0
  }

  measure: ninety_ninth_percentile_working_days {
    label: "99th Percentile Delivery Elapsed Working Days"
    type: percentile
    percentile: 99
    sql: ${delivery_elapsed_working_days};;
    drill_fields: [detail*]
    description: "99th percentile of working days elapsed between the order being placed and the item being delivered"
    value_format_name: decimal_0
  }



  #}

  ###########################
  # ----DUMMY-MEASURES----#
  ###########################


}

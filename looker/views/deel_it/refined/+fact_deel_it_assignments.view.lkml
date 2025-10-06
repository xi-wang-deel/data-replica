include: "../base/fact_deel_it_assignments.view.lkml"

view: +fact_deel_it_assignments {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250617 ;;
  ## Updated date: 20250617 ;;
  ## Description: 'Extended fact_deel_it_assignments view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [public_id, public_item_id, status, assigned_user_country_code, assigned_user_country_name, assignment_exception, delivery_shipment_status, item_ownership, product_name, product_category, parent_product_category, sku, supplier_name]
    }
  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{
  # Add parameters as needed
  #}

  ##################
  # ---CUSTOM DIMENSIONS---#
  ##################

  #{
  dimension: assignment_details_link {
    label: "View Assignment Details in Hofy Admin"
    description: "A clickable link to the assignment details page in the Hofy admin app."
    type: string
    sql: ${TABLE}.id;;
    html: <a href="https://admin.app.hofy.com/assignments/delivery/assignment/{{ value }}/details" target="_blank">https://admin.app.hofy.com/assignments/delivery/assignment/{{ value }}/details</a> ;;
  }


  #}

  ##################
  # ----MEASURES----#
  ##################

  #{
    measure: count_assignments {
    label: "Count Assignments"
    type: count
    drill_fields: [detail*]
    description: "Count the number of distinct assignments"
    value_format_name: decimal_0
    } 

    measure: count_items {
    label: "Count Items"
    type: count_distinct 
    sql: ${item_id};;
    drill_fields: [detail*]
    description: "Count the number of distinct items"
    value_format_name: decimal_0 
    } 

    measure: count_users {
    label: "Count Users"
    type: count_distinct 
    sql: ${user_id};;
    drill_fields: [detail*]
    description: "Count the number of distinct users" 
    value_format_name: decimal_0 
    } 


     



  #}
}

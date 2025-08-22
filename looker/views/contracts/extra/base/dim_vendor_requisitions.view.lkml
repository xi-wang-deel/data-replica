view: dim_vendor_requisitions {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_vendor_requisitions
   -- if prod -- analytics.extras.dim_vendor_requisitions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:03/07/25;;
## Updated date:03/07/25;;
## Description:'This table contains information to link vendors to specific requisitions which that vandor is participating in. Table is at the granularity of the vendor_requisition_id';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: vendor_requisition_id {
    primary_key: yes
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_requisition_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_vendor_id {
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_vendor_id ;;
    description: "Reference to the OrganizationVendor entity"
  }

  dimension: vendor_id {
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_id ;;
    description: "Reference to the Vendor entity"
  }

  dimension: requisition_id {
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.requisition_id ;;
    description: "Reference to the Requisition entity"
  }

  dimension: created_by_id {
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.created_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: updated_by_id {
    hidden: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.updated_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: fee_title {
    group_label: "Vendor Requisition data"
    type: string
    sql: ${TABLE}.fee_title ;;
    description: "Copy of vendor fee title"
  }

  dimension: fee_description {
    group_label: "Vendor Requisition data"
    type: string
    sql: ${TABLE}.fee_description ;;
    description: "Copy vendor fee description"
  }

  dimension_group: created_at {
    group_label: "Vendor Requisition dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the record is created"
  }

  dimension_group: updated_at {
    group_label: "Vendor Requisition dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record is updated"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the vendor requisition"
    group_label: "Vendor Requisition data"
  }

  dimension: work_order_status {
    type: string
    sql: ${TABLE}.work_order_status ;;
    description: "Status of the work order"
    group_label: "Vendor Requisition data"
  }

  dimension: work_order_hirer_signer_ip {
    type: string
    sql: ${TABLE}.work_order_hirer_signer_ip ;;
    description: "IP address of hirer who signed the work order"
    group_label: "Vendor Requisition data"
  }

  dimension: work_order_vendor_signer_ip {
    type: string
    sql: ${TABLE}.work_order_vendor_signer_ip ;;
    description: "IP address of vendor who signed the work order"
    group_label: "Vendor Requisition data"
  }

  dimension: work_order_vendor_signature {
    type: string
    sql: ${TABLE}.work_order_vendor_signature ;;
    description: "Vendor signature"
    group_label: "Vendor Requisition data"
  }

  dimension: work_order_hirer_signature {
    type: string
    sql: ${TABLE}.work_order_hirer_signature ;;
    description: "Hirer signature"
    group_label: "Vendor Requisition data"
  }

  dimension: vendor_source {
    type: string
    sql: ${TABLE}.vendor_source ;;
    description: "Source of the Vendor"
    group_label: "Vendor Requisition data"
  }

  dimension: days_to_first_candidate_submission {
    type: number
    sql: ${TABLE}.days_to_first_candidate_submission ;;
    description: "Days to submit the first candidate from time of requsition approval"
    group_label: "Vendor Requisition data"
  }

  dimension_group: work_order_status_updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.work_order_status_updated_at ;;
    description: "Date when work order status was updated"
    group_label: "Work Order dates"
  }

  dimension_group: work_order_created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.work_order_created_at ;;
    description: "Date when work order was created"
    group_label: "Work Order dates"
  }

  dimension_group: work_order_vendor_signed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.work_order_vendor_signed_at ;;
    description: "Date when the work order is signed by vendor"
    group_label: "Work Order dates"
  }

  dimension_group: work_order_hirer_signed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.work_order_hirer_signed_at ;;
    description: "Date when the work order is signed by hirer"
    group_label: "Work Order dates"
  }

  dimension_group: status_updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.status_updated_at ;;
    description: "Date when status was updated"
    group_label: "Vendor Requisition dates"
  }

  dimension: work_order_vendor_signed_by_profile_id {
    type: string
    sql: ${TABLE}.work_order_vendor_signed_by_profile_id ;;
    description: "Vendor Profile FK of the user who signed the work order"
    group_label: "IDs"
  }

  dimension: work_order_hirer_signed_by_profile_id {
    type: string
    sql: ${TABLE}.work_order_hirer_signed_by_profile_id ;;
    description: "Hirer Profile FK of the user who signed the work order"
    group_label: "IDs"
  }

  dimension: status_updated_by_profile_id {
    type: string
    sql: ${TABLE}.status_updated_by_profile_id ;;
    description: "References profile who updated the vendor requisition status"
    group_label: "IDs"
  }

}

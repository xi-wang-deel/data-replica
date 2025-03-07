view: dim_vendor_requisitions {
  fields_hidden_by_default: yes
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

#{

  dimension: vendor_requisition_id {
    primary_key: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_requisition_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_vendor_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_vendor_id ;;
    description: "Reference to the OrganizationVendor entity"
  }

  dimension: vendor_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_id ;;
    description: "Reference to the Vendor entity"
  }

  dimension: requisition_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.requisition_id ;;
    description: "Reference to the Requisition entity"
  }

  dimension: created_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.created_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: updated_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.updated_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: fee_title {
    group_label: "Vendor Requisition info"
    type: string
    sql: ${TABLE}.fee_title ;;
    description: "Copy of vendor fee title"
  }

  dimension: fee_description {
    group_label: "Vendor Requisition info"
    type: string
    sql: ${TABLE}.fee_description ;;
    description: "Copy vendor fee description"
  }

  dimension_group: created_at {
    group_label: "Vendor Requisition info"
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
    description: "Timestamp when the record is created"
  }

  dimension_group: updated_at {
    group_label: "Vendor Requisition info"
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
    description: "Timestamp when the record is updated"
  }

#}

}

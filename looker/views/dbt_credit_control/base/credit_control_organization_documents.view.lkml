view: credit_control_organization_documents {
  sql_table_name:
   -- if dev -- dev_analytics.payments.credit_control_organization_documents
   -- if prod -- analytics.payments.credit_control_organization_documents
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:12/24/24;;
## Updated date:12/24/24;;
## Description:;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_documents_id {
    type: string
    sql: ${TABLE}.organization_documents_id ;;
    description: "Document id"
    primary_key: yes
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization id"
  }

  dimension: document_type {
    type: string
    sql: ${TABLE}.document_type ;;
    description: "Document type. It can be `DEMAND_LETTER` or `LEGAL_LETTER`"
  }

  dimension: organization_document_status {
    type: string
    sql: ${TABLE}.organization_document_status ;;
    description: "Status of the document. Currently they're all 'GENERATED'"
  }

  dimension: key {
    type: string
    sql: ${TABLE}.key ;;
    description: "Key for the document. Includes a path to the generated pdf"
  }

  dimension_group: generation_requested_at {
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
    sql: ${TABLE}.generation_requested_at ;;
    description: "Timestamp when the document generation was requested"
  }

  dimension_group: created_at {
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
    description: "Timestamp when the document was created"
  }

  dimension_group: updated_at {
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
    description: "Timestamp when the document was updated"
  }

  dimension: details {
    type: string
    sql: ${TABLE}.details ;;
    description: "JSON containing document details"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_documents {
    type: count_distinct
    sql:   ${organization_documents_id};;
  }

  measure: count_organizations {
    type: count_distinct
    sql:   ${organization_id};;
  }

#}

}

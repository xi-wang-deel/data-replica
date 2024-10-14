view: fact_mobility_contract_documents {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_contract_documents
   -- if prod -- analytics.mobility.fact_mobility_contract_documents
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/01/24;;
## Updated date:04/01/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique ID for the record"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract id, external key to the deel contract.oid"
  }

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    description: "ID for the record document type, used to join on document types table (visa types table)"
  }

  dimension: document_id {
    type: string
    sql: ${TABLE}.document_id ;;
    description: "Unique ID of the visa document"
  }

  dimension_group: expiry {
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
    sql: ${TABLE}.expiry_date ;;
    description: "Date the document will expire"
  }

  dimension: sponsored_by {
    type: string
    sql: ${TABLE}.sponsored_by ;;
    description: "Who is the sponsor of the document, deel, the client or the worker"
  }

}

view: deel_mobility_immigration_wallets {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_mobility.deel_mobility_immigration_wallets
   -- if prod -- analytics.dbt_mobility.deel_mobility_immigration_wallets
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/02/24;;
## Updated date:04/02/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [immigration_wallet_id,
            document_id,
            case_id,
            is_tracked,
            expiry_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: immigration_wallet_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.immigration_wallet_id ;;
    description: "Unique ID for the record"
  }

  dimension: version {
    type: number
    sql: ${TABLE}.version ;;
    description: "What number version is the current document"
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
    description: "Timestamp for record creation"
  }

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    description: "Unique ID for the Record"
  }

  dimension: document_type_country {
    type: string
    sql: ${TABLE}.document_type_country ;;
    description: "country of the document type"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Unique ID for the record"
  }

  dimension: document_id {
    type: string
    sql: ${TABLE}.document_id ;;
    description: "Unique ID for the record document"
  }

  dimension: is_tracked {
    type: yesno
    sql: ${TABLE}.has_expiration ;;
    description: "Does the document have a expiration date"
  }

  dimension: expiry_date {
    type: date
    sql: ${TABLE}.expiry_date ;;
    description: "date for record expiration date"
  }

  dimension_group: last_version_created_at {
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
    sql: ${TABLE}.last_version_created_at ;;
    description: "what time was the latest version of the document created at"
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "Id of the user who owns the document"
  }

  dimension: author_id {
    type: string
    sql: ${TABLE}.author_id ;;
    description: "Id of the user who uploaded the document"
  }

  dimension: document_uploaded_by {
    type: string
    sql: ${TABLE}.document_uploaded_by ;;
    description: "Who uploaded the document based on the author id"
  }

  dimension: immigration_document_requirement_description {
    type: string
    sql: ${TABLE}.immigration_document_requirement_description ;;
    description: "description of the document requirement"
  }

  dimension: immigration_document_requirement_type {
    type: string
    sql: ${TABLE}.immigration_document_requirement_type ;;
    description: "what type of immigration document requirement is this record for"
  }

  dimension: country_requirements_country {
    type: string
    sql: ${TABLE}.country_requirements_country ;;
    description: "country of the requirement"
  }

  dimension: process_type_name {
    type: string
    sql: ${TABLE}.process_type_name ;;
    description: "Name of the process type"
  }

  dimension: country {
    type: string
    sql: ifnull(${document_type_country}, ${country_requirements_country}) ;;
    description: "Country of the document"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

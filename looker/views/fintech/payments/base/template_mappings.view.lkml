view: template_mappings {
  sql_table_name:
   -- if dev -- dev_analytics.payments.template_mappings
   -- if prod -- analytics.payments.template_mappings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:03/21/25;;
## Updated date:03/21/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: template_mapping_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.template_mapping_id ;;
    description: "system public id - unique key"
  }

  dimension: template_id {
    type: string
    sql: ${TABLE}.template_id ;;
    description: "id of template created for this request"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Id of the related organization"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "id of legal entity for which template has been requested"
  }

  dimension: requester_profile_id {
    type: string
    sql: ${TABLE}.requester_profile_id ;;
    description: "id of profile that has requested template"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "name of provider (bank or another PSP) for which template has been requested"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "currency code for which template has been requested"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "current status of template mapping"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "country code for which template has been requested"
  }

  dimension: rail {
    type: string
    sql: ${TABLE}.rail ;;
    description: "name of payment rail (SEPA, SWIFT, ACH, etc.) for which template has been requested"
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
    description: "template mapping creation time"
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
    description: "template mapping update time"
  }

#}

}

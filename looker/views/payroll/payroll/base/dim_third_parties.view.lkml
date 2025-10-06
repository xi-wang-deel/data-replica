view: dim_third_parties {
  label: "dim_third_parties"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_third_parties
    -- if prod -- analytics.payroll.dim_third_parties
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/28/2024;;
## Updated date:02/28/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      third_party_name,
      third_party_id,
      third_party_label,
      third_party_type,
      third_party_country,
      created_at_time,
      updated_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table PK. It is the concat of third party id and entity id"
  }

  dimension: third_party_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.third_party_id ;;
    description: "Third Party ID"
  }

  dimension: external_method_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.external_method_id ;;
    description: "Payment method reference to payment service"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Entity ID with third party exception"
  }

  dimension: third_party_name {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.third_party_name ;;
    description: "Name of third party"
  }

  dimension: third_party_label {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.third_party_label ;;
    description: "The client facing name of the third party"
  }

  dimension: third_party_country {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.third_party_country ;;
    description: "Country of third party"
  }

  dimension: third_party_type {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.third_party_type ;;
    description: ""
  }

  dimension: default_payer {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.default_payer ;;
    description: ""
  }

  dimension: remittance_cadence {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.remittance_cadence ;;
    description: "Remittance cadence of third party"
  }

  dimension: remittance_cadence_description {
    type: string
    group_label: "Third Party Information"
    sql: ${TABLE}.remittance_cadence_description ;;
    description: "Description of remittance cadence when user choose the Other option"
  }

  dimension: is_archived {
    type: yesno
    group_label: "Third Party Information"
    sql: ${TABLE}.is_archived ;;
    description: "TRUE if the third party is archived"
  }

  dimension: is_mandatory_for_all_entities {
    type: yesno
    group_label: "Third Party Information"
    sql: ${TABLE}.is_mandatory_for_all_entities ;;
    description: "TRUE if the third party is mandatory for all entities"
  }

  dimension: bank_name {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.bank_name ;;
    description: "Name of the bank"
  }

  dimension: bank_country_code {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.bank_country_code ;;
    description: "Country code of the bank. It is registered as alpha2 country code"
  }

  dimension: currency {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.currency ;;
    description: "Currency code of the bank transfer. It is registered in three letters format."
  }

  dimension: iban {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.iban ;;
    description: "Bank IBAN code"
  }

  dimension: swift_bic {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.swift_bic ;;
    description: "Bank SWIFT BIC code"
  }

  dimension: address_line_1 {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.address_line_1 ;;
    description: "First address line of entity the method belongs to"
  }

  dimension: address_line_2 {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.address_line_2 ;;
    description: "Second address line of entity the method belongs to"
  }

  dimension: city {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.city ;;
    description: "City of entity the method belongs to"
  }

  dimension: country_code {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.country_code ;;
    description: "Country code of lead. It is registered as alpha2 country code."
  }

  dimension: full_name {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.full_name ;;
    description: "Full name of entity the method belongs to"
  }

  dimension: original_name {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.original_name ;;
    description: "Original name of entity the method belongs to"
  }

  dimension: postal_code {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.postal_code ;;
    description: "Postal code of entity the method belongs to"
  }

  dimension: province_state {
    type: string
    group_label: "Bank Information"
    sql: ${TABLE}.province_state ;;
    description: "Province state of entity the method belongs to"
  }

  dimension_group: created_at {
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
    description: "Creation date of the third party record"
  }

  dimension_group: updated_at {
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
    description: "Last updated time for the third party record"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_third_party_profiles {
    type: count_distinct
    sql: ${TABLE}.third_party_id ;;
    drill_fields: [detail*]
    description: "Count distinct third party profiles"
  }

  measure: count_external_third_party_profiles {
    type: count_distinct
    sql: ${TABLE}.third_party_id ;;
    filters: [third_party_type: "EXTERNAL"]
    drill_fields: [detail*]
    description: "Count distinct external third party profiles"
  }

  measure: count_internal_third_party_profiles {
    type: count_distinct
    sql: ${TABLE}.third_party_id ;;
    filters: [third_party_type: "INTERNAL"]
    drill_fields: [detail*]
    description: "Count distinct internal third party profiles"
  }

  measure: count_legal_entities {
    type: count_distinct
    sql: ${TABLE}.legal_entity_id ;;
    drill_fields: [detail*]
    description: "Count distinct legal entities with a specific third party"
  }

  measure: count_countries_with_third_parties {
    type: count_distinct
    sql: ${TABLE}.third_party_country ;;
    drill_fields: [detail*]
    description: "Count distinct countries with at least one third party"
  }


#}

}

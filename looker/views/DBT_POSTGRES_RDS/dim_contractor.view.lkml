view: dim_contractor {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_CONTRACTOR"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }


  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: gender {
    type: string
    sql: null ;;
  }

  dimension: birth_date {
    type: string
    sql: case
          when try_to_numeric(split_part(${TABLE}."BIRTH_DATE", '/', 2)) > 12
            then concat(split_part(${TABLE}."BIRTH_DATE", '/', 3), '-', split_part(${TABLE}."BIRTH_DATE", '/', 1), '-', split_part(${TABLE}."BIRTH_DATE", '/', 2))
          else ${TABLE}."BIRTH_DATE"
        end;;
    html: {{ rendered_value | date: "%Y-%m-%d" }} ;;
  }

  dimension: residential_country {
    type: string
    sql: ${TABLE}."RESIDENTIAL_COUNTRY" ;;
  }

  dimension: residential_province {
    type: string
    sql: ${TABLE}."RESIDENTIAL_PROVINCE" ;;
  }

  dimension: residential_province_name {
    type: string
    sql: case
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ON' then 'Ontario'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'QC' then 'Quebec'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NS' then 'Nova Scotia'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NB' then 'New Brunswick'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MB' then 'Manitoba'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'BC' then 'British Columbia'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'PE' then 'Prince Edward Island'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SK' then 'Saskatchewan'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AB' then 'Alberta'
          when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NL' then 'Newfoundland and Labrador'
          else ${TABLE}."RESIDENTIAL_PROVINCE"
        end
          ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }

  dimension: zip {
    type: string
    sql: case
          when ${residential_country} = 'CA' then
            insert(replace(replace(upper(${TABLE}."ZIP"), ' ', ''), 'AB,', ''), 4, 0, ' ')
          else ${TABLE}."ZIP"
        end ;;
  }

  dimension: is_deel_card_user {
    type: number
    sql: ${TABLE}."IS_DEEL_CARD_USER" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: got_deel_card_at {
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
    sql: CAST(${TABLE}."GOT_DEEL_CARD_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: phone_code {
    type: string
    sql: ${TABLE}."PHONE_CODE" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }

  dimension: total_advances {
    type: number
    sql: ${TABLE}."TOTAL_ADVANCES" ;;
  }

  dimension: advance_user_type {
    type: string
    sql: ${TABLE}."ADVANCE_USER_TYPE" ;;
    description: "One-time, repeat, or no advances."
  }

  dimension: preferred_withdrawal_method {
    type: string
    sql: ${TABLE}."PREFERRED_WITHDRAWAL_METHOD" ;;
    description: "Default withdrawal method selected by contractor in the platform"
  }

  ######################
  # CUSTOM DIMENSIONS
  ######################

  dimension: phone_number_with_code {
    type: string
    sql: concat(${phone_code}, ${phone_number}) ;;
  }

  ######################
  # MEASURES
  ######################

  measure: count {
    type: count
    drill_fields: [id, name]
  }
}

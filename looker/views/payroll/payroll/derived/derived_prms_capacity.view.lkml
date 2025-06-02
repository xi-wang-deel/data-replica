view: derived_prms_capacity {
    derived_table: {
      sql: select ADMIN_PROFILE_ID,
             ASSIGNED_EMAIL,
             ASSIGNED_FULL_NAME,
             case
                when ASSIGNED_ROLE like '%GP%' then 'GP'
                when ASSIGNED_ROLE like '%EOR%' then 'EOR'
                else null
             end as experience_type,
             count(distinct COUNTRY_CODE) as country_assigned,
             1/count(distinct COUNTRY_CODE) as prm_capacity_per_country

      from OPS.DIM_COUNTRY_ASSIGNMENTS
      where ASSIGNED_ROLE in ('PRM','GP PRM','EOR PRM')
      group by all ;;
    }

    dimension: admin_profile_id {
      type: string
      primary_key: yes
      sql: ${TABLE}."ADMIN_PROFILE_ID" ;;
    }

    dimension: assigned_email {
      type: string
      sql: ${TABLE}."ASSIGNED_EMAIL" ;;
    }

    dimension: assigned_full_name {
      type: string
      sql: ${TABLE}."ASSIGNED_FULL_NAME" ;;
    }


    dimension: country_assigned {
      type: number
      sql: ${TABLE}."COUNTRY_ASSIGNED" ;;
    }

    dimension: prm_per_country {
      hidden: yes
      type: number
      sql: ${TABLE}."PRM_CAPACITY_PER_COUNTRY" ;;
    }

    dimension: experience_type {
      type: string
      sql: ${TABLE}."EXPERIENCE_TYPE" ;;
    }

    measure: prm_capacity_per_country {
      type: sum
      value_format: "0.00"
      sql: ${prm_per_country} ;;
      drill_fields: [detail*]
    }

    set: detail {
      fields: [
        admin_profile_id,
        assigned_email,
        assigned_full_name,
        country_assigned,
        prm_per_country
      ]


    }
}

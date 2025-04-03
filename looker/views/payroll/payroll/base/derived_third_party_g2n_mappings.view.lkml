view: derived_third_party_g2n_mappings {
    derived_table: {
      sql: select distinct
              tp.third_party_id,
              tp.third_party_name,
              tp.third_party_type,
              tp.third_party_country,
              g.third_party_g2n_mapping_group_id,
              g.icp_name,
              case when g.icp_name ilike 'DEEL-%' and g.icp_name ilike '%-GP' then true else false end as is_deel_iso_gp_third_party,
              case when icp_name ilike '%DEEL%' then substr(g.icp_name,9,3) else null end as experience_type,
              g.group_mapping_scope,
              g.state,
              g.group_created_at,
              g.group_reviewed_at

      from PAYROLL.DIM_THIRD_PARTIES tp
      left join PAYROLL.FACT_THIRD_PARTY_G2N_MAPPING_GROUPS g
      on tp.third_party_id = g.third_party_id;;
    }
    dimension: third_party_id {
      type: string
      sql: ${TABLE}."THIRD_PARTY_ID" ;;
    }

    dimension: third_party_name {
      type: string
      sql: ${TABLE}."THIRD_PARTY_NAME" ;;
    }

    dimension: third_party_type {
      type: string
      sql: ${TABLE}."THIRD_PARTY_TYPE" ;;
    }

    dimension: third_party_country {
      type: string
      sql: ${TABLE}."THIRD_PARTY_COUNTRY" ;;
    }

    dimension: third_party_g2n_mapping_group_id {
      type: string
      sql: ${TABLE}."THIRD_PARTY_G2N_MAPPING_GROUP_ID" ;;
    }

    dimension: icp_name {
      type: string
      sql: ${TABLE}."ICP_NAME" ;;
    }

    dimension: experience_type {
      type: string
      sql: ${TABLE}."EXPERIENCE_TYPE" ;;
    }

    dimension: group_mapping_scope {
      type: string
      sql: ${TABLE}."GROUP_MAPPING_SCOPE" ;;
    }

    dimension: state {
      type: string
      sql: ${TABLE}."STATE" ;;
    }

  dimension: is_deel_iso_gp_third_party {
    type: yesno
    sql: ${TABLE}.is_deel_iso_gp_third_party ;;
    description: "This third party is formatted as DEEL-[ISO-2-letter-country-code]-GP"
  }

    dimension_group: group_created {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."GROUP_CREATED_AT" ;;
    }

    dimension_group: group_reviewed {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."GROUP_REVIEWED_AT" ;;
    }

  measure: count_third_parties {
    type: count_distinct
    sql: ${third_party_id} ;;
    description: "Count distinct third parties"
    drill_fields: [detail*]
  }

  measure: count_third_parties_with_g2n_mapping {
    type: count_distinct
    sql: ${third_party_id} ;;
    filters: [third_party_g2n_mapping_group_id: "-NULL"]
    description: "Count distinct third parties"
    drill_fields: [detail*]
  }

  measure: count_third_parties_deel_iso_gp {
    type: count_distinct
    sql: ${third_party_id} ;;
    filters: [is_deel_iso_gp_third_party: "yes"]
    description: "Count distinct third parties that are formatted as DEEL-[ISO-2-letter-country-code]-GP"
    drill_fields: [detail*]
  }

  measure: pct_third_parties_with_g2n_mapping {
    type: number
    sql: ${count_third_parties_with_g2n_mapping}/${count_third_parties} ;;
    description: "Pct of third parties with g2n mapping out of all third parties"
  }

    set: detail {
      fields: [
        third_party_id,
        third_party_name,
        third_party_type,
        third_party_country,
        third_party_g2n_mapping_group_id,
        icp_name,
        group_mapping_scope,
        state,
        group_created_raw,
        group_reviewed_raw
      ]
    }
  }

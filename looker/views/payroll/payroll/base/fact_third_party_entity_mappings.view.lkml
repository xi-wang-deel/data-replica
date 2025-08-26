view: fact_third_party_entity_mappings {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_third_party_entity_mappings
   -- if prod -- analytics.payroll.fact_third_party_entity_mappings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/18/2025;;
## Updated date:02/18/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table PK"
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}.third_party_id ;;
    description: "Third Party Id"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Payroll legal entity id"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of the organization to which this entity belongs. Every organization can have more than one entity"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of the legal entity"
  }

  dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}.legal_entity_country_code ;;
    description: "The country of legal entity"
  }

  dimension: third_party_name {
    type: string
    sql: ${TABLE}.third_party_name ;;
    description: ""
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "The experience type of the entity mapping"
  }

  dimension: is_archived {
    type: yesno
    sql: ${TABLE}.is_archived ;;
    description: "TRUE if the third party is archived"
  }

  dimension: is_mandatory_for_all_entities {
    type: yesno
    sql: ${TABLE}.is_mandatory_for_all_entities ;;
    description: "TRUE if the third party is mandatory for all entities"
  }

  dimension: count_entities_per_country {
    type: number
    sql: ${TABLE}.count_entities_per_country ;;
    description: "The count of distinct active entities in that third party's country"
  }

  dimension_group: entity_mapping_created {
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
    sql: ${TABLE}.entity_mapping_created_at ;;
    description: "The entity mapping created at timestamp"
  }

  dimension_group: entity_mapping_updated {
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
    sql: ${TABLE}.entity_mapping_updated_at ;;
    description: "The entity mapping updated at timestamp"
  }

  dimension: link_key {
    type: string
    sql: CONCAT(${third_party_id}, '::', ${payroll_legal_entity_id}) ;;
    hidden: yes
    description: "The link between Third Party and Entity"
  }

  dimension: has_g2n_mapping {
    type: yesno
    sql: EXISTS (
          SELECT 1
          FROM ${fact_third_party_g2n_mapping_groups.SQL_TABLE_NAME} g
          WHERE g.third_party_id = ${third_party_id}
            AND CAST(g.legal_entity_id AS VARCHAR) = CAST(${payroll_legal_entity_id} AS VARCHAR)
            AND g.g2n_column_id IS NOT NULL
        ) ;;
    description: "TRUE if this link has been also mapped to G2N"
    }

##################
#---MEASURES---  #
##################

# Total unique links (distinct TP–Entity pairs)
  measure: links {
    type: count_distinct
    sql: ${link_key} ;;
    drill_fields: [detail*]
    label: "Third Party <> Entity Links"
    description: "Count distinct links between Third Party and Entity"
  }

# final metric: distinct links that have a G2N mapping (de-duplicated)
  measure: links_with_g2n_mapping {
    label: "Total Third Party <> Entity Links w G2N Mapping"
    type: count_distinct
    sql: CASE WHEN ${has_g2n_mapping} THEN ${link_key} END ;;
    drill_fields: [detail*]
    description: "Count distinct links between Third Party and Entity with G2N mapping"

  }

  measure: count_third_parties_mapped {
    type: count_distinct
    sql: ${third_party_id} ;;
    description: "Count distinct third parties mapped"
    drill_fields: [detail*]
  }

  measure: count_payroll_entities_mapped_to_thirdparty {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count distinct legal entities mapped"
    drill_fields: [detail*]
  }

  measure: count_third_parties_mandatory {
    type: count_distinct
    sql: ${third_party_id} ;;
    description: "Count distinct third parties mandatory"
    filters: [is_mandatory_for_all_entities: "yes"]
    drill_fields: [detail*]
  }

  measure: count_third_parties_optional_mapped {
    type: count_distinct
    sql: ${third_party_id} ;;
    description: "Count distinct third parties optional but are mapped to at least one entity"
    filters: [is_mandatory_for_all_entities: "no"]
    drill_fields: [detail*]
  }

  set: detail { fields: [third_party_id, third_party_name, payroll_legal_entity_id, legal_entity_name, experience_type, entity_mapping_created_date, is_mandatory_for_all_entities] }


#}

}

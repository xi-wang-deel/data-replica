view: fact_third_party_g2n_mapping_groups {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_third_party_g2n_mapping_groups
   -- if prod -- analytics.payroll.fact_third_party_g2n_mapping_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:05/01/2025;;
## Updated date:05/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}.third_party_id ;;
    description: "Third party ID"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}.icp_id ;;
    description: "ICP ID"
  }

  dimension: third_party_g2n_mapping_group_id {
    type: string
    sql: ${TABLE}.third_party_g2n_mapping_group_id ;;
    description: "Mapping group ID"
  }

  dimension: g2n_column_id {
    type: string
    sql: ${TABLE}.g2n_column_id ;;
    description: "G2N column ID"
  }

  dimension: icp_name {
    type: string
    sql: ${TABLE}.icp_name ;;
    description: "ICP name"
  }

  dimension: g2n_mapping_group_name {
    type: string
    sql: ${TABLE}.g2n_mapping_group_name ;;
    description: "G2N mapping group name"
  }

  dimension: group_mapping_scope {
    type: string
    sql: ${TABLE}.group_mapping_scope ;;
    description: "Group mapping scope. E.g, 'COUNTRY'"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "Mapping state, E.g, 'REVIEWED'"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Column's category. E.g, 'Employer Contributions'"
  }

  dimension: sub_category {
    type: string
    sql: ${TABLE}.sub_category ;;
    description: "Column's sub category."
  }

  dimension: g2n_column_name {
    type: string
    sql: ${TABLE}.g2n_column_name ;;
    description: "G2N column's name"
  }

  dimension_group: group_reviewed {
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
    sql: ${TABLE}.group_reviewed_at ;;
    description: "Group's reviewed at timestamp"
  }

  dimension_group: group_created {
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
    sql: ${TABLE}.group_created_at ;;
    description: "Group's created at timestamp"
  }

  dimension_group: group_updated {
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
    sql: ${TABLE}.group_updated_at ;;
    description: "Group's updated at timestamp"
  }

  dimension_group: column_created {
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
    sql: ${TABLE}.column_created_at ;;
    description: "Column's created at timestamp"
  }

  dimension_group: column_updated {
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
    sql: ${TABLE}.column_updated_at ;;
    description: "Column's updated at timestamp"
  }

  dimension: is_mapped_to_g2n {
    type: yesno
    sql: ${group_mapping_scope} = 'COUNTRY' ;;
    description: "TRUE if the third party is mapped as mandatory for the country"
  }

#########################
#---MEASURES---#
#########################

  measure: count_entities_g2n_mapped {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    label: "Count Entities with G2N mapping"
    description: "Number of entities that are mapped to G2N through the third party"
    drill_fields: [third_party_id, icp_name, icp_id, legal_entity_id, dim_legal_entity.legal_entity_name]
  }


#}

}

view: fact_partner_portal_relationships {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_partner_portal_relationships
   -- if prod -- analytics.connectivity.fact_partner_portal_relationships
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:' This models shows Partner Portal events, including portal activations and partner-client organization relationships.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: partner_portal_relationship_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.partner_portal_relationship_id ;;
    description: "Unique ID for the partner portal relationship event."
  }

  dimension: partner_organization_id {
    type: number
    sql: ${TABLE}.partner_organization_id ;;
    description: "ID of the partner organization with portal access."
  }

  dimension: client_organization_id {
    type: number
    sql: ${TABLE}.client_organization_id ;;
    description: "ID of the client organization being managed by the partner."
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}.client_profile_id ;;
    description: "ID of the profile added to the client organization."
  }

  dimension: client_user_id {
    type: number
    sql: ${TABLE}.client_user_id ;;
    description: "ID of the user who owns the profile added to the client organization."
  }

  dimension: partnership_created_by_user_id {
    type: number
    sql: ${TABLE}.partnership_created_by_user_id ;;
    description: "ID of the admin user who created the partner-client relationship."
  }

  dimension: partner_type {
    type: string
    sql: ${TABLE}.partner_type ;;
    description: "Type of partner."
  }

  dimension: total_clients_managed_by_partner {
    type: number
    sql: ${TABLE}.total_clients_managed_by_partner ;;
    description: "Number of unique clients managed by the partner."
  }

  dimension: total_partners_per_client {
    type: number
    sql: ${TABLE}.total_partners_per_client ;;
    description: "Number of unique partners managing the client organization."
  }

  dimension: is_partner_portal_enabled {
    type: yesno
    sql: ${TABLE}.is_partner_portal_enabled ;;
    description: "True if partner portal was enabled."
  }

  dimension_group: partner_portal_enabled_at {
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
    sql: ${TABLE}.partner_portal_enabled_at ;;
    description: "Timestamp when the partner organization enabled the portal."
  }

  dimension_group: first_partnership_created_at {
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
    sql: ${TABLE}.first_partnership_created_at ;;
    description: "Earliest timestamp for the partner-client relationship."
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
    description: "The timestamp when the row was created."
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
    description: "The timestamp when the row was updated."
  }

#}

}

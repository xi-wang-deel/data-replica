view: dim_published_integrations {
  sql_table_name: 
   -- if dev -- dev_analytics.connectivity.dim_published_integrations
   -- if prod -- analytics.connectivity.dim_published_integrations
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARCO_MONG' ;;
## Created date:09/30/25;;
## Updated date:09/30/25;;
## Description:'This model contains one row for each published integration on the AppStore.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: integration_schema_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.integration_schema_id ;;
    description: "Unique identifier for the integration schema that has been published."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc."
  }

  dimension: built_by {
    type: string
    sql: ${TABLE}.built_by ;;
    description: "Indicates who built the integration - either `deel` for Deel-built integrations or `partner` for partner-built integrations."
  }

  dimension_group: published_at {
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
    sql: ${TABLE}.published_at ;;
    description: "Timestamp when the latest version of the integration was published."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_integrations {
    type: count_distinct
    sql: ${integration_schema_id} ;;
    description: "Total number of published integrations."
  }

  measure: count_deel_built_integrations {
    type: count_distinct
    sql: ${integration_schema_id} ;;
    filters: [built_by: "deel"]
    description: "Total number of published integrations built by Deel."    
  }

  measure: count_partner_built_integrations {
    type: count_distinct
    sql: ${integration_schema_id} ;;
    filters: [built_by: "partner"]
    description: "Total number of published integrations built by Partner."
  }

#}
}

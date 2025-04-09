view: fact_deel_engage_linked_urls {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_linked_urls
   -- if prod -- analytics.engage.fact_deel_engage_linked_urls
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/27/25;;
## Updated date:03/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: linked_url_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.linked_url_id ;;
    description: "The ID of the linked url, primary key"
  }

  dimension: url_linkable_linked_url_id {
    type: string
    sql: ${TABLE}.url_linkable_linked_url_id ;;
    description: "The Linkable linked url"
  }

  dimension_group: linked_url_updated_at {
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
    sql: ${TABLE}.linked_url_updated_at ;;
    description: "The last update timestamp"
  }

  dimension_group: linked_url_created_at {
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
    sql: ${TABLE}.linked_url_created_at ;;
    description: "The creation timestamp"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The name of the linked url"
  }

  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
    description: "The linked url"
  }

  dimension: url_linkable_id {
    type: string
    sql: ${TABLE}.url_linkable_id ;;
    description: "Url Linkable ID"
  }

  dimension: url_linkable_type {
    type: string
    sql: ${TABLE}.url_linkable_type ;;
    description: "Linked Url type"
  }

  dimension_group: url_linked_url_created_at {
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
    sql: ${TABLE}.url_linked_url_created_at ;;
    description: "Creation timestamp"
  }

  dimension_group: url_linked_url_updated_at {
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
    sql: ${TABLE}.url_linked_url_updated_at ;;
    description: "Last update timestamp"
  }

  dimension: has_url {
    type: string
    html:
    {% if value == 'yes' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %};;
    sql: CASE WHEN ${TABLE}.url IS NULL THEN 'no' ELSE 'yes' END;;
    description: "True if a Linked url has been added to the goal"
  }

##################
#---MEASURES---#
##################

  measure: count_linked_urls {
    type: count
    description: "Count of Linked URLs"
  }

#}

}

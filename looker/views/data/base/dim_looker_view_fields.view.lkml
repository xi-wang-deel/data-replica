view: dim_looker_view_fields {

  sql_table_name:
   -- if dev -- dev_analytics.data_internal.dim_looker_view_fields
   -- if prod -- analytics.data_internal.dim_looker_view_fields
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/14/24;;
## Updated date:06/14/24;;
## Description:' This model stores the mapping between active views & the fields it stores.';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The unique identifier for each entry in the Looker query history."
  }

  dimension: model_name {
    hidden: yes
    type: string
    sql: ${TABLE}.model_name ;;
    description: "This field specifies the name of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source."
  }

  dimension: explore_name {
    hidden: yes
    type: string
    sql: ${TABLE}.explore_name ;;
    description: "This field indicates the technical name of the Looker explore. It is used internally within Looker to reference the explore in LookML and other configurations. The name should follow consistent naming conventions to ensure clarity and ease of use."
  }

  dimension: view_name {
    hidden: yes
    type: string
    sql: ${TABLE}.view_name ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the new view name assigned to the table in the join."
  }

  dimension: view_original_name {
    hidden: yes
    type: string
    sql: ${TABLE}.view_original_name ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Specifies the original view from which the field is derived."
  }

  dimension: field_category {
    type: string
    sql: ${TABLE}.field_category ;;
    description: "Categorizes the field into Dimensions or Measures based on its characteristics or purpose. Field categories help organize and classify fields for easier navigation and analysis."
  }

  dimension: field_type {
    type: string
    sql: ${TABLE}.field_type ;;
    description: "Describes the data type of the field. Field types specify the kind of data that can be stored in a particular field, such as text, numeric, date, etc."
  }

  dimension: field_full_name {
    type: string
    sql: ${TABLE}.field_full_name ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Presents the full name or identifier of the field in Looker (view + field name)"
  }

  dimension: field_name {
    type: string
    sql: ${TABLE}.field_name ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Denotes the name or identifier of the field. Field names are used to reference specific fields when querying or analyzing data."
  }

  dimension: field_description {
    type: string
    sql: ${TABLE}.field_description ;;
    description: "Provides a description or explanation of the purpose and meaning of the field. Field descriptions help users understand the significance of each field."
  }

  dimension: field_full_label {
    type: string
    sql: ${TABLE}.field_full_label ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Represents the full label or display name of the field."
  }

  dimension: field_short_label {
    type: string
    sql: ${TABLE}.field_short_label ;;
    html: <a href="https://deel.cloud.looker.com{{ lookml_link._value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Indicates a shortened or abbreviated label for the field."
  }

  dimension: macro_label_short {
    hidden: yes
    type: string
    sql: ${TABLE}.macro_label_short ;;
    description: "Refers to a shortened or abbreviated label to be used by the create_lookml macro."
  }

  dimension: field_group_label {
    type: string
    sql: ${TABLE}.field_group_label ;;
    description: "Specifies the label or category under which the field is grouped."
  }

  dimension: macro_field_group_label {
    hidden: yes
    type: string
    sql: ${TABLE}.macro_field_group_label ;;
    description: "Refers to a the field_group label to be used by the create_lookml macro."
  }

  dimension: field_sql {
    type: string
    sql: ${TABLE}.field_sql ;;
    description: "Contains the SQL code or expression associated with the field ."
  }

  dimension: lookml_link {
    type: string
    sql: ${TABLE}.lookml_link ;;
    description: "Provides a link or reference to the LookML definition associated with the field."
  }

  dimension: field_lookml_layer {
    type: string
    sql: ${TABLE}.field_lookml_layer ;;
    description: "LookML layering allows for organizing code into flexible layers, enabling dimensions and logic to be defined and refined across multiple views. This field defines the `field_layer` which can be base, refinements, or extended layers, enhancing code readability and modularity within Looker projects."
  }

  dimension: usage_count_last_90_days {
    type: string
    sql: ${TABLE}.usage_count_last_90_days ;;
    description: "Indicates the number of times the field has been used within Looker reports, dashboards, or queries. This metric helps assess the usage and relevance of the field in data analysis in the last 90 days."
  }

  dimension: is_field_unused_last_90_days {
    type: yesno
    sql: ${TABLE}.is_field_unused_last_90_days ;;
    description: "Flags whether the field has been used within Looker reports, dashboards, or queries in the last 90 days"
  }

  dimension: is_field_hidden {
    type: yesno
    sql: ${TABLE}.is_field_hidden ;;
    description: "Flags whether the field is hidden or not visible by default in Looker interfaces, such as reports or dashboards. Hidden fields are typically used for internal calculations or intermediate steps."
  }

  dimension: is_field_primary_key {
    type: yesno
    sql: ${TABLE}.is_field_primary_key ;;
    description: "Indicates whether the field serves as a primary key within the associated table or dataset. Primary keys uniquely identify each record in a table and are essential for data integrity."
  }

  dimension_group: field_inserted_at {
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
    sql: ${TABLE}.field_inserted_at ;;
    description: "Specifies the timestamp or date when the field was inserted or added to the table."
  }

  dimension: field_tags {
    type: string
    sql: ${TABLE}.field_tags ;;
    description: "Contains tags or metadata associated with the field. Field tags provide additional context or classification for organizing and searching fields."
  }

  dimension: dbt_table_reference {
    group_label: "DBT"
    label: "DBT Table Reference"
    type: string
    sql: ${TABLE}.dbt_table_reference ;;
    html: <a href="https://dbt-docs.srd.deel.tools/#!/model/model.snowflake.{{ dbt_custom_table_reference._value }}" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16> {{ value }}</a> ;;
    description: "Full table name of the table"
  }

  dimension: dbt_custom_table_reference {
    hidden: yes
    group_label: "DBT"
    label: "DBT Table Reference"
    type: string
    sql: lower(SPLIT_PART(${TABLE}.dbt_table_reference, '.', 3)) ;;
    description: "Custom table name to use in html value"
  }

  dimension: dbt_field_paths {
    group_label: "DBT"
    label: "DBT Field Paths"
    type: string
    sql: ${TABLE}.dbt_field_paths ;;
    description: "All possible lineages leading to the column. If there are multiple lineages, these are comma-separated."
  }

  dimension: dbt_field_source_nodes {
    group_label: "DBT"
    label: "DBT Field Source Nodes"
    type: string
    sql: ${TABLE}.dbt_field_source_nodes ;;
    description: "All of the 'first' nodes, or raw source nodes, of each possible path to the column."
  }

  dimension: dbt_field_source_table {
    group_label: "DBT"
    label: "DBT Field Source Table"
    type: string
    sql: ${TABLE}.dbt_field_source_table ;;
    description: "Table sourcing the node "
  }

  dimension: dbt_is_field_sensitive {
    group_label: "DBT"
    label: "Is DBT Field Sensitive?"
    type: yesno
    sql: ${TABLE}.dbt_is_field_sensitive ;;
    description: "Boolean indicating if the columns contain sensitive data (based on source column, but applies to target column also)"
  }


#}

}

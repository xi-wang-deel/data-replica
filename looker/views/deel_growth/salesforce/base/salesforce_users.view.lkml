view: salesforce_users {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_users
    -- if prod -- analytics.salesforce.salesforce_users
    ;;

  dimension: country {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: management_email_route {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}.access_email_route ;;
  }

  dimension: is_in_current_user_management_route {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: yesno
    sql: contains(${management_email_route}, '{{ _user_attributes["email"] }}') ;;
    }

  dimension: deel_department {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."DEEL_DEPARTMENT" ;;
  }

  dimension: user_timezone {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."USER_TIMEZONE" ;;
  }

  dimension: hours_to_utc {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."HOURS_TO_UTC" ;;
  }

  dimension: email {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: is_manager {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: yesno
    sql: ${TABLE}."IS_MANAGER" ;;
  }

  dimension: is_integration {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: yesno
    sql: ${TABLE}.is_integration ;;
  }

  dimension: is_currently_active {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: yesno
    sql: ${TABLE}."IS_CURRENTLY_ACTIVE" ;;
  }

  dimension: manager {
    hidden: yes
    type: string
    description: "Based on manager_c"
    sql: ${TABLE}."MANAGER" ;;
  }

  dimension: manager_name {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    description: "Based on manager_id"
    sql: ${TABLE}."MANAGER_NAME" ;;
  }

  dimension: manager_email {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    description: "Based on manager_id"
    sql: ${TABLE}."MANAGER_EMAIL" ;;
  }

  dimension: manager_id {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    description: "Based on manager_id"
    sql: ${TABLE}."MANAGER_ID" ;;
  }

  dimension: name {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    # label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    sql: ${TABLE}."NAME" ;;
  }

  dimension: products {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."PRODUCTS" ;;
  }

  dimension: region {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: region_tier {
    hidden: yes
    type: string
    sql: ${TABLE}."REGION_TIER" ;;
  }

  dimension: role {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: sales_role {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."SALES_ROLE" ;;
  }

  dimension: cs_role {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."CS_ROLE" ;;
  }

  dimension: sales_lead {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."SALES_LEAD" ;;
  }

  dimension: segment {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    # alias: [account_owner.segment_clean]

  }

  dimension: sub_segment {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."SUB_SEGMENT" ;;
  }

  dimension: seniority_level {
    hidden: yes
    type: string
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: sub_department {
    hidden: yes
    type: string
    sql: ${TABLE}."SUB_DEPARTMENT" ;;
  }

  dimension: sub_region {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: team {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    type: string
    sql: ${TABLE}."TEAM" ;;
  }

  dimension: title {
    hidden: yes
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension_group: user_created {
    group_label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %}"
    label: "Created"
    # hidden: yes
    type: time
    timeframes: [date, month]
    sql: CAST(${TABLE}."USER_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension: user_id {
    hidden: yes
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension_group: user_last_modified {
    hidden: yes
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."USER_LAST_MODIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}

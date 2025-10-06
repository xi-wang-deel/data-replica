view: dim_deel_org_chart_relationships {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.dim_deel_org_chart_relationships
    -- if prod -- analytics.data_internal.dim_deel_org_chart_relationships
      ;;


  ###### IDs #######

  dimension: id {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.engage_org_profile_id ;;
    description: "HRIS Deel relationship Identifier"
  }

  # dimension: organization_id {
  #   type: number
  #   hidden: yes
  #   sql: ${TABLE}.organization_id ;;
  #   description: "HRIS Deel organization Identifier"
  # }

  # dimension: parent_profile_id {
  #   type: number
  #   hidden: yes
  #   sql: ${TABLE}.parent_profile_id ;;
  #   description: "HRIS Deel Parent profile Identifier"
  # }

  # dimension: child_profile_id {
  #   type: number
  #   hidden: yes
  #   sql: ${TABLE}.child_profile_id ;;
  #   description: "HRIS Deel Child profile Identifier"
  # }


  ###### DIMENSIONS #######

  dimension: parent_profile_work_email {
    label: "Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.manager_deel_work_email ;;
    description: "Direct Manager email defined in the platform"
  }

  dimension: child_profile_work_email {
    label: "Employee Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "Employee email that is under the Direct Manager defined in the platform"
  }

  dimension: custom_label_manager_email {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Email"
    group_label: "Deel Org Chart"
    #hidden: yes
    type: string
    sql: ${TABLE}.manager_deel_work_email ;;
    description: "Direct Manager email defined in the platform"
  }

  dimension: custom_label_manager_name {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    group_label: "Deel Org Chart"
    #hidden: yes
    type: string
    sql: ${TABLE}.manager_name ;;
    description: "Direct Manager name defined in the platform"
  }

  # dimension_group: created_at{
  #   type: time
  #   label: "Created At"
  #   group_label: "Deel Org Chart"
  #   timeframes: [
  #     raw,
  #     time,
  #     hour,
  #     hour_of_day,
  #     date,
  #     day_of_week,
  #     week,
  #     month,
  #     quarter,
  #     year
  #   ]
  #   #convert_tz: no
  #   #datatype: date
  #   sql: ${TABLE}.created_at ;;
  #   description: "This dimension represents the timestamp when a relationship was created. It provides information about the exact date and time a relationship was initially registered within the deel platform. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of relationships creation over different time intervals and identifying any patterns or trends over time."
  # }

  # dimension_group: updated_at{
  #   type: time
  #   label: "Updated At"
  #   group_label: "Deel Org Chart"
  #   timeframes: [
  #     raw,
  #     time,
  #     hour,
  #     hour_of_day,
  #     date,
  #     day_of_week,
  #     week,
  #     month,
  #     quarter,
  #     year
  #   ]
  #   #convert_tz: no
  #   #datatype: date
  #   sql: ${TABLE}.updated_at ;;
  #   description: "This dimension represents the timestamp when a relationship was updated. It provides information about the exact date and time a relationship was modified within the deel platform. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of relationships modifications over different time intervals and identifying any patterns or trends over time."
  # }

  ###### Custom DIMENSIONS #######


  ###### MEASURES #######
  measure: count {
    type: count
    drill_fields: [detail*]
  }
  measure: count_managers {
    type: count_distinct
    sql: ${parent_profile_work_email} ;;
    drill_fields: [detail*]
  }

  ###### PARAMETERS #######


  ###### SETS #######
  set: detail {
    fields: [parent_profile_work_email, child_profile_work_email]
  }

  set: view_pure_set {
    fields: [parent_profile_work_email, child_profile_work_email]
  }


}

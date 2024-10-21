view: dim_wiki_user_groups {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.dim_wiki_user_groups
   -- if prod -- analytics.deel_wiki.dim_wiki_user_groups
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'This model is the mart layer for wiki users groups details.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_group_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.user_group_id ;;
    description: "Table Primary Key"
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User ID linked to a specific group ID"
  }

  dimension: group_id {
    hidden: yes
    type: number
    sql: ${TABLE}.group_id ;;
    description: "Group linked to a specific user ID"
  }

  dimension: group_name {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    group_label: "1 - User Groups Details"
    type: string
    sql: ${TABLE}.group_name ;;
    description: "Group name"
  }

  dimension_group: group_created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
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
    description: "Group creation timestamp"
  }

  dimension_group: group_updated_at {
    label: "Updated"
    group_label: "2 - Updated At Timeframes"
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
    description: "Group update timestamp"
  }

#}

}

view: dim_wiki_users {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.dim_wiki_users
   -- if prod -- analytics.deel_wiki.dim_wiki_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'This model is the mart layer for wiki users details.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User table primary key"
  }

  dimension: user_name {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Name"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_name ;;
    description: "User Name"
  }

  dimension: user_email {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Email"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_email ;;
    description: "User email"
  }

  dimension_group: user_created_at {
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
    sql: ${TABLE}.user_created_at ;;
    description: "User creation timestamp"
  }

  dimension_group: user_updated_at {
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
    sql: ${TABLE}.user_updated_at ;;
    description: "User update timestamp"
  }

  dimension_group: user_last_login_at {
    label: "Last Login"
    group_label: "2 - Last Login At Timeframes"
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
    sql: ${TABLE}.user_last_login_at ;;
    description: "User last login timestamp"
  }

########################
#---   DEEL ORg Chart--#
########################

  dimension: user_department {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Deparment"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_department ;;
    description: "User Department defined in the Deel platform"
  }

  dimension: user_direct_manager_email {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Direct Manager Email"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: user_direct_manager_name {
    label: "{% assign words = _view._name | split: '_' %} {% for word in words %}{{ word | capitalize }} {% endfor %} Direct Manager Name"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

#}

}

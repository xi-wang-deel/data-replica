include: "groups_members.view.lkml"


view: groups_members {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__groups_members ;;

  ### Field descriptions source: https://developer.zendesk.com/rest_api/docs/support/group_memberships

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.group_member_id ;;
    description: "Group member ID. Automatically assigned upon creation"
  }

  dimension: group_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.group_id ;;
    description: "The ID of a group"
  }

 #dimension: group_name {
 #  type: string
 #  # hidden: yes
 #  sql: ${TABLE}.group_name ;;
 #  description: "The Group Name to get all members"
 #}

 #dimension: pod_affiliation {
 #  type: string
 #  # hidden: yes
 #  sql:
 #  case
 #    when ${TABLE}.group_name is not null
 #    and ${TABLE}.group_name in ('Layla', 'Isaac', 'Platform', 'Norah')
 #    then ${TABLE}.group_name
 #    end;;
 #  description: "The POD Name to get all members affiliated"
 #}

  dimension: user_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.user_id ;;
    description: "The ID of an agent"
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      id,
      groups.name,
      groups.id,
      users.id,
      users.name
    ]
  }
}

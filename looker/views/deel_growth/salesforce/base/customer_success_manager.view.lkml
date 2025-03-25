# view: customer_success_manager {
#   derived_table: {
#     sql:
#       select
#         su.user_id,
#         su.name as user_name,
#         su.email as user_email,
#         su.manager_name,
#         mg.email as manager_email,
#         mg.manager_name as senior_manager_name,
#         smg.email as senior_manager_email,
#         su.segment,
#         su.region,
#         su.title,
#         su.sub_department
#       from analytics.salesforce.salesforce_users as su
#       left join analytics.salesforce.salesforce_users as mg
#           on su.manager_id = mg.user_id
#       left join analytics.salesforce.salesforce_users as smg
#           on mg.manager_id = smg.user_id
#       where su.team ilike '%success%' or su.department ilike '%success%';;
#   }
#   dimension: user_id {
#     type: string
#     primary_key: yes
#     sql: ${TABLE}.user_id ;;
#   }
#   dimension: user_name {
#     type: string
#     sql: ${TABLE}.user_name ;;
#   }
#   dimension: user_email {
#     type: string
#     sql: ${TABLE}.user_email ;;
#   }
#   dimension: manager_name {
#     type: string
#     sql: ${TABLE}.manager_name ;;
#   }
#   dimension: manager_email {
#     type: string
#     sql: ${TABLE}.manager_email ;;
#   }
#   dimension: senior_manager_name {
#     type: string
#     sql: ${TABLE}.senior_manager_name ;;
#   }
#   dimension: senior_manager_email {
#     type: string
#     sql: ${TABLE}.senior_manager_email ;;
#   }
#   dimension: csm_segment {
#     type: string
#     sql: ${TABLE}.segment ;;
#   }
#   dimension: csm_region {
#     type: string
#     sql: ${TABLE}.region ;;
#   }
#   dimension: title {
#     type: string
#     sql: ${TABLE}.title ;;
#   }
#   dimension: sub_department {
#     type: string
#     sql: ${TABLE}.sub_department ;;
#   }
# }

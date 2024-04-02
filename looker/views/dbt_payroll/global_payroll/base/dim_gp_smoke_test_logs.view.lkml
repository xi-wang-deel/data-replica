# Model is disabled by Joao at 02-April-2024 and it will be deleted soon
# view: dim_gp_smoke_test_logs {
#   sql_table_name:
#     -- if dev -- dev_analytics.dbt_product.dim_gp_smoke_test_logs
#     -- if prod -- analytics.dbt_product.dim_gp_smoke_test_logs
#     ;;

# ##################
# #---VIEW ADMIN---#
# ##################

# #{

# ## Owner:'ELIJAH_EVANS' ;;
# ## Description:'Data Owner: Elijah Evans, Payroll Analytics. Dim model for GP Smoke Tests';;

# #}

# ##################
# #------SETS------#
# ##################

# #{

#   set: detail {
#     fields: [smoke_test_at_date, smoke_test_type, contract_oid, contract_status, employment_status, org_name, legal_entity_name, admin_dash_link]
#   }

# #}

# ##################
# #---DIMENSIONS---#
# ##################

# #{

#   dimension: unique_key {
#     type: string
#     primary_key: yes
#     sql: ${TABLE}.unique_key ;;
#     description: "Table PK"
#   }

#   dimension_group: smoke_test_at {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.smoke_test_at ;;
#     description: ""
#   }

#   dimension: smoke_test_type {
#     type: string
#     sql: ${TABLE}.smoke_test_type ;;
#     description: ""
#   }

#   dimension: employee_id {
#     type: string
#     sql: ${TABLE}.employee_id ;;
#     description: ""
#   }

#   dimension: contract_oid {
#     type: string
#     sql: ${TABLE}.contract_oid ;;
#     description: ""
#   }

#   dimension: employee_number {
#     type: string
#     sql: ${TABLE}.employee_number ;;
#     description: ""
#   }

#   dimension: employment_status {
#     type: string
#     sql: ${TABLE}.employment_status ;;
#     description: ""
#   }

#   dimension: employment_state {
#     type: string
#     sql: ${TABLE}.employment_state ;;
#     description: ""
#   }

#   dimension: work_email {
#     type: string
#     sql: ${TABLE}.work_email ;;
#     description: ""
#   }

#   dimension: first_name {
#     type: string
#     sql: ${TABLE}.first_name ;;
#     description: ""
#   }

#   dimension: last_name {
#     type: string
#     sql: ${TABLE}.last_name ;;
#     description: ""
#   }

#   dimension: preferred_name {
#     type: string
#     sql: ${TABLE}.preferred_name ;;
#     description: ""
#   }

#   dimension: dob {
#     type: date
#     sql: ${TABLE}.dob ;;
#     description: ""
#   }

#   dimension: contract_status {
#     type: string
#     sql: ${TABLE}.contract_status ;;
#     description: ""
#   }

#   dimension: termination_state {
#     type: string
#     sql: ${TABLE}.termination_state ;;
#     description: ""
#   }

#   dimension: employee_start_date {
#     type: date
#     sql: ${TABLE}.employee_start_date ;;
#     description: ""
#   }

#   dimension: org_name {
#     type: string
#     sql: ${TABLE}.org_name ;;
#     description: ""
#   }

#   dimension: legal_entity_name {
#     type: string
#     sql: ${TABLE}.legal_entity_name ;;
#     description: ""
#   }

#   dimension: country_code {
#     type: string
#     sql: ${TABLE}.country_code ;;
#     description: ""
#   }

#   dimension: payment_method {
#     type: string
#     sql: ${TABLE}.payment_method ;;
#     description: ""
#   }

#   dimension: is_invite_sent {
#     type: yesno
#     sql: ${TABLE}.is_invite_sent ;;
#     description: ""
#   }

#   dimension: has_external_hris_integration {
#     type: yesno
#     sql: ${TABLE}.has_external_hris_integration ;;
#     description: ""
#   }

#   dimension: net_pay {
#     type: string
#     sql: ${TABLE}.net_pay ;;
#     description: ""
#   }

#   dimension: employment_payroll_cycle_start_date {
#     type: date
#     sql: ${TABLE}.employment_payroll_cycle_start_date ;;
#     description: ""
#   }

#   dimension: employment_payroll_cycle_end_date {
#     type: date
#     sql: ${TABLE}.employment_payroll_cycle_end_date ;;
#     description: ""
#   }

#   dimension: cycle_start_date {
#     type: date
#     sql: ${TABLE}.cycle_start_date ;;
#     description: ""
#   }

#   dimension: cycle_end_date {
#     type: date
#     sql: ${TABLE}.cycle_end_date ;;
#     description: ""
#   }

#   dimension: count_gp_contract_id {
#     type: number
#     sql: ${TABLE}.count_gp_contract_id ;;
#     description: ""
#   }

#   dimension: contract_oid_list {
#     type: string
#     sql: ${TABLE}.contract_oid_list ;;
#     description: ""
#   }

#   dimension: admin_dash_link {
#     type: string
#     sql: 'https://admin.deel.network/contracts/'||${contract_oid} ;;
#     link: {
#       label: "Admin Dash Link"
#       url: "{{ value }}"
#     }
#   }

# #}

# ##################
# #----MEASURES----#
# ##################

# #{

#   measure: count {
#     hidden: no
#     type: count
#     drill_fields: [detail*]
#   }

# #}

# }

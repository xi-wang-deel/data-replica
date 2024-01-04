-- Owner: Martin
CREATE OR REPLACE PROCEDURE RAW.SECURITY_MONITORING.update_user_by_email(email_id string, action_type string)
  returns string 
  language python
  runtime_version = '3.8'
  packages = ('snowflake-snowpark-python')
  handler = 'update_user_by_email_handler'
as

$$
def update_user_by_email_handler(session, email_id, action_type):
    output =  session.sql(f"""select NAME AS name from RAW.SECURITY_MONITORING.USERS_ACTIVE where lower(EMAIL) = lower('{email_id}')""").collect()
    exception_users = ['martin.wanjiru@deel.com', 'leonardo.henriques@deel.com', 'bilal.muhammad@deel.com']
    if output == []:
        return "User not found"
    username = output[0].asDict()["NAME"]
    if email_id.lower() in exception_users:
        return "This user is in exception list, Please contact @data-team-engineering on slack to update these users"
    if action_type.lower() == 'enable':
        try:
            return session.sql(f'ALTER USER {username} set DISABLED = FALSE').collect()[0]
        except Exception as e:
            return f'there was an error enabling the user: {e}'
    elif action_type.lower() == 'disable':
        try:
            return session.sql(f'ALTER USER {username} set DISABLED = TRUE').collect()[0]
        except Exception as e:
            return f'there was an error disabling the user: {e}'
    elif action_type.lower() == 'drop':
        try:
            return session.sql(f'drop USER {username}').collect()[0]
        except Exception as e:
            return f'there was an error dropping the user: {e}'
    else:
        return 'Incorrect action_type provided. Must be on of the following: enable, disable, drop'

$$
;
-- test with the slack ids of Monika Pavlova and Martin Wanjiru

SELECT
    'U06R38CLCP7' AS slack_user_id,
    'Monika Pavlova' AS name,
    'user' AS type_

UNION ALL

SELECT
    'U0665F70PL0',
    'Martin Wanjiru',
    'user'

UNION ALL 
SELECT
    'S0585MZ2VU2',
    'Data Engineering Team',
    'group'

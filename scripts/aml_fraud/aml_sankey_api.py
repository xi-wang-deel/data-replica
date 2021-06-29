import flask
from flask import request, jsonify

import yaml
import numpy as np
import pandas as pd
import json
import sys

from sshtunnel import SSHTunnelForwarder #Run pip install sshtunnel
from sqlalchemy.orm import sessionmaker #Run pip install sqlalchemy
from sqlalchemy import create_engine
import paramiko #Run pip install paramiko
import psycopg2 #Run pip install psycopg2-binary


app = flask.Flask(__name__)
app.config["DEBUG"] = True


@app.route('/', methods=['GET'])
def home():
    return '''<h1>Deel Client Sankey API</h1>
<p>An API for transforming client data into the necessary format for Plotly sankey diagrams for Deel admin. Used to investigate fund transfer layering.</p>'''


@app.route('/api/v1/', methods=['GET'])
def api_id():
    # Check if an ID was provided as part of the URL.
    # If ID is provided, assign it to a variable.
    # If no ID is provided, display an error in the browser.
    if 'client_id' in request.args:
        client_id = int(request.args['client_id'])
    else:
        return "Error: No client_id provided. Please specify an id."

    df, countries_df = query_database(client_id)
    df = transform_to_sankey(df, countries_df)

    nodes_df = get_nodes_df(df)
    labels_df = get_labels_df(df)

    results = {
        'client': client_id,
        'label': nodes_df['label'].tolist(),
        'customdata': nodes_df['custom_data'].tolist(),
        'source': labels_df['source'].tolist(),
        'target': labels_df['target'].tolist(),
        'value': labels_df['value'].tolist(),
    }

    # Use the jsonify function from Flask to convert Python dictionary to the JSON format.
    return jsonify(results)


import yaml
import numpy as np
import pandas as pd
import json

from sshtunnel import SSHTunnelForwarder #Run pip install sshtunnel
from sqlalchemy.orm import sessionmaker #Run pip install sqlalchemy
from sqlalchemy import create_engine
import paramiko #Run pip install paramiko
import psycopg2 #Run pip install psycopg2-binary


def query_database(client_id):
    """
    Query the stitch database for client and country data.
    :param client_id: profile_id of client
    :return: client dataframe, countries dataframe
    """

    with open("/Users/anthony/Documents/Projects/Databases/db_details.yml", 'r') as stream:
        db_details = yaml.safe_load(stream)

    with SSHTunnelForwarder(
        ('ec2-34-243-244-169.eu-west-1.compute.amazonaws.com', 22), #Remote server IP and SSH port
        ssh_username=db_details['ssh']['username'],
        ssh_pkey=db_details['ssh']['pkey_path'],
        ssh_private_key_password=db_details['ssh']['pkey_password'],
        remote_bind_address=('stitch.cluster-cbxk4jeyvaog.eu-west-1.rds.amazonaws.com', 5432)) as server: #PostgreSQL server IP and sever port on remote machine
            
            server.start() #start ssh sever
            print('Server connected via SSH')

            #connect to PostgreSQL
            local_port = str(server.local_bind_port)
            engine = create_engine(f'postgresql://{db_details["db"]["username"]}:{db_details["db"]["password"]}@127.0.0.1:' + local_port +'/stitch')
            Session = sessionmaker(bind=engine)
            session = Session()

            print('Database session created')

            #test data retrieval
            test = session.execute(f"""
                select 
                a.*,
                b.withdrawal_methods,
                b.withdrawal_countries
                from (
                    select 
                    i.user_id as client_id,
                    coalesce(team.company::json->>'legalCompanyName', pcli.company::json->>'legalCompanyName') as company_name,
                    coalesce(team.company::json->>'registeredNumber', pcli.company::json->>'registeredNumber') as company_number,
                    coalesce(team.company::json->>'country', pcli.company::json->>'country') as company_country,
                    coalesce(team.company::json->>'entityType', pcli.company::json->>'entityType') as company_type,
                    pt.senders,
                    team.name as team_name, 
                    i.contractor_id, 
                    p.name as contractor_name, 
                    p.country as country,
                    ci.company_invoice_amount_usd,
                    array_remove(array_agg(distinct i.payment_method), NULL) as payment_methods,
                    max(i.created_at) as last_invoice_date,
                    sum(i.amount / coalesce((i.rates::json->'rates'->>i.payment_currency)::float, 1)) as amount_usd,  -- can't join on transaction because using real contracts to get contractor_id
                    array_remove(array_agg(distinct i.currency), NULL) as currency_array,
                    array_remove(array_agg(distinct i.amount), NULL) as amount_array
                    from rds.invoice i
                    left join rds."Teams" team on i.team_id = team.id
                    left join rds.profile p on i.contractor_id = p.id and p.profile_type = 'contractor'
                    left join rds.profile pcli on i.user_id = pcli.id and pcli.profile_type = 'client'
                    left join (
                        select 
                        i.user_id,
                        sum(i.amount / coalesce((i.rates::json->'rates'->>i.payment_currency)::float, 1)) as company_invoice_amount_usd
                        from rds.invoice i 
                        where i.status = 'paid'
                        and i.deleted_at is null 
                        and i.root_invoice_id is null
                        group by 1
                    ) ci on i.user_id = ci.user_id
                    left join ( 
                        select i.user_id, array_agg(a.sender) as senders
                        from (select distinct regexp_split_to_table(description, '\W+') as ref, data::json->'details'->>'senderName' as sender from rds_payments."payments_Transaction") a 
                        inner join rds.invoice i on lower(a.ref) = lower(i.tx_id)
                        where a.ref ilike '%deel%' 
                        and a.sender is not null
                        group by 1
                    ) pt on i.user_id = pt.user_id
                    where i.status='paid'
                    and i.contract_id > 0
                    and i.root_invoice_id is not null
                    and i.payment_method is not null
                    and i.deleted_at is null
                    and i.user_id in (select id 
                        from rds.profile 
                        where 
                        id = {client_id}
                        or (company::json->>'legalCompanyName' = (select company::json->>'legalCompanyName' from rds.profile where id = {client_id})
                        and company::json->>'legalCompanyName' is not null)
                        )
                    -- and i.created_at >= now() - '1 month'::interval
                    group by 1,2,3,4,5,6,7,8,9,10,11
                    ) a 
                    left join (
                        select 
                        t.user_id, 
                        array_remove(array_agg(distinct w.payment_method), NULL) as withdrawal_methods, 
                        array_remove(array_agg(distinct w.payload::json->'address'->>'country'), NULL) as withdrawal_countries,
                        array_remove(array_agg(distinct pay.data::json->'address'->>'country'), NULL) as payout_countries
                        from rds.withdrawal w 
                        left join rds.transaction t on w.internal_tx_id = t.id
                        left join rds_payments."payments_Payment" pay on t.id::varchar = pay.client_ref
                        where w.status='paid'
                        and w.payment_method is not null
                        and t.transaction_type = 'pay_out'
                        and t.deleted_at is null
                        group by 1
                    ) b on a.contractor_id = b.user_id
                order by company_invoice_amount_usd desc, company_name, amount_usd desc
                """)
            
            countries = session.execute("select * from analytics.countries")
            session.close()
            
    df = pd.DataFrame(test.fetchall(), columns=test.keys())
    countries_df = pd.DataFrame(countries.fetchall(), columns=countries.keys())

    return df, countries_df


def transform_to_sankey(df, countries_df):
    """
    Create country ids and add ratings to sankey,
    :param df: client dataframe
    :param countries_df: countries dataframe
    :return: transformed client dataframe
    """
    # Fill nulls for hoverdata
    df.fillna('N/A', inplace=True)

    rating_mapping_dict = dict(zip(countries_df['alpha_2'], countries_df['rating']))
    country_name_mapping_dict = dict(zip(countries_df['alpha_2'], countries_df['name']))
    countries_df['rating'] = countries_df['alpha_2'].apply(lambda x: rating_mapping_dict[x] if x in rating_mapping_dict else 'Low')

    df['company_country_rating'] = df['company_country'].apply(lambda x: rating_mapping_dict[x] if x in rating_mapping_dict else 'N/A')
    df['country_rating'] = df['country'].apply(lambda x: rating_mapping_dict[x] if x in rating_mapping_dict else 'N/A')

    df['contractor_country'] = df['withdrawal_countries'].apply(lambda x: x[0] if x else 'null')
    df['withdrawal_countries'] = df['withdrawal_countries'].apply(lambda x: x if isinstance(x, list) else ['N/A'])
    df['withdrawal_ratings'] = df['withdrawal_countries'].apply(lambda x: [(rating_mapping_dict[i] if i in rating_mapping_dict else 'N/A') for i in x])

    df['contractor_country_rating'] = df['contractor_country'].apply(lambda x: rating_mapping_dict[x] if x in rating_mapping_dict else 'N/A')
    df['company_country_name'] = df['company_country'].replace(country_name_mapping_dict)
    df['country_name'] = df['country'].replace(country_name_mapping_dict)
    df['contractor_country_name'] = df['contractor_country'].replace(country_name_mapping_dict)

    country_df = pd.DataFrame(df['country']).drop_duplicates().reset_index(drop=True)
    start_country_id = len(np.unique(df[['client_id', 'contractor_id']].values))
    country_df['country_id'] = country_df.index + start_country_id

    contractor_country_df = pd.DataFrame(df['contractor_country']).drop_duplicates().reset_index(drop=True)
    start_contractor_country_id = max(country_df['country_id']) + 1
    contractor_country_df['contractor_country_id'] = contractor_country_df.index + start_contractor_country_id

    company_country_df = pd.DataFrame(df['company_country']).drop_duplicates().reset_index(drop=True)
    start_company_country_id = max(contractor_country_df['contractor_country_id']) + 1
    company_country_df['company_country_id'] = company_country_df.index + start_company_country_id

    # Create mapping dicts
    country_id_mapping_dict = dict(zip(country_df['country'], country_df['country_id']))
    contractor_country_id_mapping_dict = dict(zip(contractor_country_df['contractor_country'], contractor_country_df['contractor_country_id']))
    company_country_id_mapping_dict = dict(zip(company_country_df['company_country'], company_country_df['company_country_id']))

    # Add on country id
    df['country_id'] = df['country'].replace(country_id_mapping_dict)
    df['contractor_country_id'] = df['contractor_country'].replace(contractor_country_id_mapping_dict)
    df['company_country_id'] = df['company_country'].replace(company_country_id_mapping_dict)

    # Concat columns
    df['country_with_rating'] = df['country'] + ', ' + df['country_rating']
    df['contractor_country_with_rating'] = df['contractor_country'] + ', ' + df['contractor_country_rating']
    df['company_country_with_rating'] = df['company_country'] + ', ' + df['company_country_rating']

    nodes_mapping = pd.DataFrame(np.unique(df[['client_id', 'contractor_id']].values), columns=['profile_id'])
    nodes_mapping_dict = dict(zip(nodes_mapping['profile_id'], nodes_mapping.index))

    df['new_client_id'] = df['client_id'].replace(nodes_mapping_dict)
    df['new_contractor_id'] = df['contractor_id'].replace(nodes_mapping_dict)

    return df


def get_nodes_df(df):
    """
    Create nodes_df structure.
    :param df: transformed dataframe
    :return: sankey nodes dataframe
    """
    # nodes_df labels must start from index=0

    # Company
    company_unique_df = df.drop_duplicates(
        ['new_client_id','company_name'])[['new_client_id', 'company_name', 
                                    'company_country', 'company_country_rating', 
                                    'company_number', 'company_type', 'payment_methods',
                                        'client_id', 'senders']].rename(
        columns={'new_client_id': 'id', 'company_name': 'label', 'senders': 'details1', 
                'client_id': 'details2', 'company_country': 'details3', 'company_country_rating': 'details4',
                'company_number': 'details5', 'company_type': 'details6',
                'payment_methods': 'details7'})

    company_unique_df['details1'] = 'Payment Entity: ' + company_unique_df['details1'].apply(lambda x: str(x))
    company_unique_df['details2'] = 'Client ID: ' + company_unique_df['details2'].apply(lambda x: str(x))
    company_unique_df['details3'] = 'Country: ' + company_unique_df['details3']
    company_unique_df['details4'] = 'Country Risk: ' + company_unique_df['details4']
    company_unique_df['details5'] = 'Company Number: ' + company_unique_df['details5']
    company_unique_df['details6'] = 'Company Type: ' + company_unique_df['details6']
    company_unique_df['details7'] = 'Payment Methods: ' + company_unique_df['details7'].apply(lambda x: ','.join(x))

    # Contractor
    contractor_unique_df =  df.drop_duplicates(
            ['new_contractor_id','contractor_name'])[['new_contractor_id','contractor_name', 
                                                'withdrawal_countries', 'withdrawal_ratings', 
                                                'team_name', 'withdrawal_methods', 'contractor_id']].rename(
            columns={'new_contractor_id': 'id', 'contractor_name': 'label', 'contractor_id': 'details1',
                    'withdrawal_countries': 'details2', 'withdrawal_ratings': 'details3',
                    'team_name': 'details4', 'withdrawal_methods': 'details5'})

    contractor_unique_df['details1'] = 'Contractor ID: ' + contractor_unique_df['details1'].apply(lambda x: str(x))
    contractor_unique_df['details2'] = 'Withdrawal Countries: ' + contractor_unique_df['details2'].apply(lambda x: ','.join(x))
    contractor_unique_df['details3'] = 'Country Risks: ' + contractor_unique_df['details3'].apply(lambda x: ','.join(x))
    contractor_unique_df['details4'] = 'Team Name: ' + contractor_unique_df['details4']
    contractor_unique_df['details5'] = 'Withdrawal Methods: ' + contractor_unique_df['details5'].apply(lambda x: ','.join(x))

    # Entity Country
    entity_country_unique_df = df.drop_duplicates(
        ['company_country_id','company_country_with_rating'])[['company_country_id','company_country_with_rating', 
                                            'company_country_name', 'company_country_rating']].rename(
        columns={'company_country_id': 'id', 'company_country_with_rating': 'label',
                'company_country_name': 'details1', 'company_country_rating': 'details2'})

    entity_country_unique_df['details1'] = 'Entity Country: ' + entity_country_unique_df['details1']
    entity_country_unique_df['details2'] = 'Entity Country Risk: ' + entity_country_unique_df['details2']

    # Country
    country_unique_df = df.drop_duplicates(
        ['country_id','country_with_rating'])[['country_id','country_with_rating', 
                                            'country_name', 'country_rating']].rename(
        columns={'country_id': 'id', 'country_with_rating': 'label',
                'country_name': 'details1', 'country_rating': 'details2'})

    country_unique_df['details1'] = 'Country: ' + country_unique_df['details1']
    country_unique_df['details2'] = 'Country Risk: ' + country_unique_df['details2']

    # Withdrawal Country
    withdrawal_country_unique_df = df.groupby(['contractor_country_id','contractor_country_with_rating', 
                                            'contractor_country_name', 'contractor_country_rating']).agg(
        contractor_count = pd.NamedAgg(column = 'contractor_country_id', aggfunc='count')).reset_index().rename(
        columns={'contractor_country_id': 'id', 'contractor_country_with_rating': 'label',
                'contractor_country_name': 'details1', 'contractor_country_rating': 'details2',
                'contractor_count': 'details3'})

    withdrawal_country_unique_df['details1'] = 'Country: ' + withdrawal_country_unique_df['details1']
    withdrawal_country_unique_df['details2'] = 'Country Risk: ' + withdrawal_country_unique_df['details2']
    withdrawal_country_unique_df['details3'] = 'Contractor Count: ' + withdrawal_country_unique_df['details3'].apply(lambda x: str(x))

    # nodes_df
    nodes_df = pd.concat([company_unique_df, contractor_unique_df, entity_country_unique_df, country_unique_df, withdrawal_country_unique_df]).sort_values('id').set_index('id')
    nodes_df['custom_data'] = nodes_df[['details1', 'details2', 'details3', 'details4', 'details5', 'details6', 'details7']].fillna('').values.tolist()
    nodes_df = nodes_df[['label', 'custom_data']]

    return nodes_df


def get_labels_df(df):
    """
    Create label_df structure: source, target, value, colour.
    :param df: transformed dataframe
    :return: sankey labels dataframe
    """
    # r
    labels_df = pd.concat([
        df.groupby(['new_client_id', 'company_country_id']).agg(
            total_amount_usd = pd.NamedAgg(column = 'amount_usd', aggfunc='sum')).reset_index().rename(
            columns={'new_client_id': 'source', 'company_country_id': 'target', 'total_amount_usd': 'value'}),
        df.groupby(['company_country_id', 'country_id']).agg(
            total_amount_usd = pd.NamedAgg(column = 'amount_usd', aggfunc='sum')).reset_index().rename(
            columns={'company_country_id': 'source', 'country_id': 'target', 'total_amount_usd': 'value'}),
        df.groupby(['country_id', 'contractor_country_id']).agg(
            total_amount_usd = pd.NamedAgg(column = 'amount_usd', aggfunc='sum')).reset_index().rename(
            columns={'country_id': 'source', 'contractor_country_id': 'target', 'total_amount_usd': 'value'}),
    ])

    if len(df) <= 50:
        labels_df = pd.concat([
            labels_df,
        df.groupby(['contractor_country_id', 'new_contractor_id']).agg(
            total_amount_usd = pd.NamedAgg(column = 'amount_usd', aggfunc='sum')).reset_index().rename(
            columns={'contractor_country_id': 'source', 'new_contractor_id': 'target', 'total_amount_usd': 'value'}),
    ])

    return labels_df


if __name__ == "__main__":
    app.run()

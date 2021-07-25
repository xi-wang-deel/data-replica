# Boiler plate, just copy and paste this everywhere
import json
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.dynamicframe import DynamicFrame

# Extra imports
from functools import reduce
from pyspark.sql.functions import col, split, regexp_extract, when

# Custom libs
from utils.config import get_secret
from utils.etl import ETL


# Similar to a Spark Context
glueContext = GlueContext(SparkContext.getOrCreate())

# Constants
region_name = "eu-west-1"
secret_name = "prod/db/stitch"
destination_schema = "analytics"
destination_table = "base_sessions"

# Get credentials
stitch_credentials = json.loads(get_secret(secret_name, region_name))
credentials = {
     "host": stitch_credentials.get("host"),
     "port": stitch_credentials.get("port"),
     "db": stitch_credentials.get("dbClusterIdentifier"),
     "username": stitch_credentials.get("username"),
     "password": stitch_credentials.get("password")
}

# Read tables
heap_sessions = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_heap_sessions")
heap_user_migrations = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_heap_user_migrations")
heap_users = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_heap_users")
rds_users= glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_rds_users")

# Switch to DataFrame
heap_sessions_df = heap_sessions.toDF()
heap_user_migrations_df = heap_user_migrations.toDF()
heap_users_df = heap_users.toDF()
rds_users_df = rds_users.toDF()

# Transform
s = heap_sessions_df.alias("s")
um = heap_user_migrations_df.alias("um")
u = heap_users_df.alias("u")
du = rds_users_df.alias("du")
channel_col = when(col("s.utm_source").like("%google%") & (col("s.utm_medium") == "cpc"), "google_paid_ads")\
.when((col("s.utm_source").like("%twitter%") | (col("s.utm_source") == "tw"))\
     & (col("s.utm_medium") == "social"), "organic_twitter")\
.when((col("s.utm_source").like("%facebook%") | (col("s.utm_source") == "fb") | (col("s.utm_source").like("%instagram%")) | (col("s.utm_source") == "ig"))\
     & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "facebook_paid_ads")\
.when((col("s.utm_source").like("%twitter%") | (col("s.utm_source") == "tw"))\
     & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "twitter_paid_ads")\
.when((col("s.utm_source").like("%linkedin%") | (col("s.utm_source") == "li"))\
     & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "linkedin_paid_ads")\
.when(col("s.utm_source").like("%bing%")\
       & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "bing_paid_ads")\
.when(col("s.utm_source").like("%reddit%")\
       & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "reddit_paid_ads")\
.when(col("s.utm_source").like("%quora%")\
       & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm") | (col("s.utm_medium") == "article")), "quora_paid_ads")\
.when(col("s.utm_source").like("%trustpilot%") & (col("s.utm_medium") == "company_profile"), "trustpilot")\
.when(col("s.utm_source").like("%capterra%") & (col("s.utm_medium") == "company_profile"), "capterra")\
.when(col("s.utm_source").like("%g2%") & (col("s.utm_medium") == "company_profile"), "g2")\
.when(col("s.utm_source").like("%geekonomy%") & (col("s.utm_medium") == "podcast"), "geekonomy")\
.when(((~col("s.utm_source").like("%google%"))\
      & (~col("s.utm_source").like("%facebook%"))\
      & (col("s.utm_source") != "fb")\
      & (~col("s.utm_source").like("%instagram%"))\
      & (col("s.utm_source") != "ig")\
      & (~col("s.utm_source").like("%twitter%"))\
      & (col("s.utm_source") != "tw")\
      & (~col("s.utm_source").like("%linkedin%"))\
      & (col("s.utm_source") != "li")\
      & (~col("s.utm_source").like("%bing%")))\
      & ((col("s.utm_medium") == "cpc") | (col("s.utm_medium") == "cpm")), "other_paid_ads")\
.when(col("s.landing_page_query").like("%gclid%") | col("s.referrer").like("%gclid%"), "google_paid_ads")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%facebook%")\
      & (col("s.referrer").like("%utm_medium=cpc%") | col("s.referrer").like("%utm_medium=cpm%")), "facebook_paid_ads")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%linkedin%")\
      & (col("s.referrer").like("%utm_medium=cpc%") | col("s.referrer").like("%utm_medium=cpm%")), "linkedin_paid_ads")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%quora%")\
      & (col("s.referrer").like("%utm_medium=cpc%") | col("s.referrer").like("%utm_medium=cpm%") | col("s.referrer").like("%utm_medium=article%")), "quora_paid_ads")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%reddit%")\
      & (col("s.referrer").like("%utm_medium=cpc%") | col("s.referrer").like("%utm_medium=cpm%")), "reddit_paid_ads")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%trustpilot%") & col("s.referrer").like("%utm_medium=company_profile%"), "trustpilot")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%capterra%") & col("s.referrer").like("%utm_medium=company_profile%"), "capterra")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%g2%") & col("s.referrer").like("%utm_medium=company_profile%"), "g2")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%geekonomy%") & col("s.referrer").like("%utm_medium=podcast%"), "geekonomy")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%utm_source=sendgrid.com&utm_medium=email%"), "email")\
.when(col("s.referrer").like("%letsdeel%") & col("s.referrer").like("%utm_source=bing&utm_medium=cpc%"), "bing_paid_ads")\
.when(col("s.landing_page").like("%letsdeel.com/partner%"), "partnerships")\
.when(col("s.landing_page").like("%?source=%"), "affiliates")\
.when(col("s.utm_medium").like("%email%") | col("s.referrer").like("%sendgrid.com%"), "email")\
.when((col("s.utm_source").like("%google%")\
      | (col("s.utm_source").like("%facebook%"))\
      | (col("s.utm_source") == "fb")\
      | (col("s.referrer").like("%facebook%"))\
      | (col("s.utm_source").like("%instagram%"))\
      | (col("s.utm_source") == "ig")\
      | (col("s.referrer").like("%instagram%"))\
      | (col("s.utm_source").like("%twitter%"))\
      | (col("s.utm_source") == "tw")\
      | (col("s.referrer").like("%t.co%"))\
      | (col("s.utm_source").like("%linkedin%"))\
      | (col("s.utm_source") == "li")\
      | (col("s.referrer").like("%linkedin%"))\
      | (col("s.utm_source").like("%bing%")))\
      & (col("s.utm_medium").isNull()), "organic_social")\
.when((col("s.utm_source") == "deel_blog")\
      & (col("s.utm_medium") == "banner"), "blog_banners")\
.when((col("s.referrer").like("%google%") | col("s.utm_source").like("%google%"))\
      & (col("s.landing_page").like("%tutorials%") | col("s.landing_page").like("%blog%")), "organic_content")\
.when((col("s.referrer").like("%google%") | col("s.utm_source").like("%google%")) \
      & (~col("s.landing_page").like("%tutorials%") & ~col("s.landing_page").like("%blog%")), "organic_core")\
.when((col("s.referrer").isNull() & col("s.landing_page_query").isNull())\
     | (col("s.referrer").like("%letsdeel%") & col("s.landing_page_query").isNull()), "other")\
.otherwise('long_tail')
flag_col = when(~col("s.landing_page").like("%letsdeel%"), "dev_user")\
.when(split(col("s.landing_page"),'\\.')[0].isin("demo","app","microverse"), "app_user")\
.otherwise("website_user")\

r = s.join(um, col("um.from_user_id") == col("s.user_id"), how="left")\
.join(u, col("u.user_id") == col("um.to_user_id"), how="left")\
.join(du, col("du.email") == col("u.identity"), how="left")\
.select([
    col("s.session_id").alias("heap_session_id"),
    col("s.user_id").alias("heap_user_id"),
    col("du.id").alias("deel_user_id"), 
    col("du.email").alias("deel_user_email"), 
    col("u.identity").alias("heap_identity"), 
    col("s.time").alias("heap_session_time"), 
    col("s.city"),
    col("s.region"),
    col("s.country"),
    col("s.device_type"),
    col("s.landing_page"),
    col("s.landing_page_query"),
    col("s.library"),
    col("s.platform"),
    col("s.referrer"),
    col("s.utm_campaign"),
    col("s.utm_content"),
    col("s.utm_medium"),
    col("s.utm_source"),
    col("s.utm_term")]
).withColumn("channel", channel_col)\
.withColumn("user_type", flag_col)

# Write
etl = ETL()
etl.write(df=r, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table)
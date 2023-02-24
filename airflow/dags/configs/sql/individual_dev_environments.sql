-- table to keep all users that need an individual environment generated every night
create table DEV_RAW.DATA_TEAM.INDIVIDUAL_ENVIRONMENTS (
	user_id int primary key,
    preferred_db_prefix varchar
)
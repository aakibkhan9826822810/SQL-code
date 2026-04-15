-- import data 
-- load Json file into objects
SET @json = CAST(LOAD_FILE('C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/school.json') AS CHAR)

select LOAD_FILE('C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/school.json')

-- to see the School data 
select 
	jt.name,
	jt.age,
	jt.city
from json_table(@json, '$.school' 
	COLUMNS(
		name varchar(50) path '$.name',
		age varchar(100) path '$.place',
		city int path '$.dise'
	)) as jt;

-- to see the class data 
select 
	Cla.sections,
	Cla.stream
from json_table(@json, '$.school.class[*]' 
	COLUMNS(
		sections varchar(50) path '$.section',
		stream varchar(100) path '$.stream'
	)) as Cla;

-- to see a students data 
select
	stu.id,
	stu.name,
	stu.age,
	stu.mail,
	stu.DOB
from json_table(@json, '$.school.class[*].students[*]' 
	COLUMNS(
		id int path '$.id',
		name varchar(50) path '$.name',
		age int path '$.age',
		mail varchar(100) path '$.email',
		DOB varchar(50) path '$.DOB'
	)) as stu;



-- to see a students data with class
select
	stu.id,
	stu.name,
	cla.sections,
	cla.stream
from json_table(@json, '$.school.class[*]' 
	COLUMNS(
		sections varchar(50) path '$.section',
		stream varchar(100) path '$.stream',
		stu_data json path '$.students[*]'
	)) as cla
join json_table(stu_data, '$[*]' 
	columns(
		id int path '$.id',
		name varchar(50) path '$.name' 
)) as stu



select @json;
SELECT JSON_VALID(@json);
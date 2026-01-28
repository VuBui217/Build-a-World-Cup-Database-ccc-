#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
# reset tables
echo $($PSQL "truncate table games, teams restart identity;")

# read csv
cat games.csv | while IFS=',' read year round winner opponent wgoals ogoals
do
  # skip header
  if [[ $year != "year" ]]
  then
    # insert winner team if missing
    winner_id=$($PSQL "select team_id from teams where name='$winner';")
    if [[ -z $winner_id ]] # winner_id is empty
    then
      # insert current winner team to table
      echo $($PSQL "insert into teams(name) values('$winner');") > /dev/null
      winner_id=$($PSQL "select team_id from teams where name='$winner';")
    fi

    # insert opponent team if missing
    opponent_id=$($PSQL "select team_id from teams where name='$opponent';")
    if [[ -z $opponent_id ]] # opponent_id is empty
    then
      # insert current opponent team to table
      echo $($PSQL "insert into teams(name) values('$opponent');") > /dev/null
      opponent_id=$($PSQL "select team_id from teams where name='$opponent';")
    fi

    # insert game row
    echo $($PSQL "insert into games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) values($year, '$round', $winner_id, $opponent_id, $wgoals, $ogoals);")
    fi
done


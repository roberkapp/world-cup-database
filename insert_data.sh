#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # We skip the first row with the column names
  if [[ $YEAR != 'year' ]]
    then
    # We search for a coincidence to know if the team was already stored.
    ALREADY_STORED=$($PSQL "
      SELECT name 
      FROM teams
      WHERE name = '$WINNER' OR name = '$OPPONENT'
    ")
    
    # If there was no team stored we insert both.
    if [[ -z $ALREADY_STORED ]]
      then
      INSERTION=$($PSQL "
        INSERT INTO teams(name)
        VALUES('$WINNER'),('$OPPONENT')
      ")
    # If the winner was stored then we insert the opponent.
    elif [[ $WINNER == $ALREADY_STORED  ]]
      then
      INSERTION=$($PSQL "
        INSERT INTO teams(name)
        VALUES('$OPPONENT')
      ")
    # If the opponent was stored we insert the winner.
    elif [[ $OPPONENT == $ALREADY_STORED ]]
      then
      INSERTION=$($PSQL "
        INSERT INTO teams(name)
        VALUES('$WINNER')
      ")
    # In case both were stored we just print that msg.
    else
      echo -e "\nBoth teams were already stored."
    fi

  # We search for the WINNER_ID 
  WINNER_ID=$($PSQL "
    SELECT team_id
    FROM teams
    WHERE name = '$WINNER';
  ")

  # We search for the OPPONENT_ID (loser)
  OPPONENT_ID=$($PSQL "
    SELECT team_id
    FROM teams
    WHERE name = '$OPPONENT';
  ")

  # Insertions in games table.
  GAME_ROW=$($PSQL "
    INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
    VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)
  ")
  echo '$GAME_ROW'

  fi
done

echo "Insertion completed."
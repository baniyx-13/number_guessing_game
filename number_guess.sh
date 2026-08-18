#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Secret number generate karna (1 to 1000)
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Username prompt
echo "Enter your username:"
read USERNAME

# Database se user search karna
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_DATA ]]
then
  # Naya user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Database me new user enter karna
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0);")
else
  # Purana user
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Guessing Game Start
echo "Guess the secret number between 1 and 1000:"
read GUESS

NUMBER_OF_GUESSES=1

# Loop jab tak sahi number guess na ho
while true
do
  # Check ki input integer hai ya nahi
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi

  read GUESS
  ((NUMBER_OF_GUESSES++))
done

# Correct Guess Output
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

# Database UPDATE logic
# 1. Latest games_played aur best_game query karein
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME';")
IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"

NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))

# 2. Check agar best_game NULL hai ya current guesses purane best_game se kam hain
if [[ -z $BEST_GAME || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
then
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED, best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME';")
else
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED WHERE username='$USERNAME';")
fi
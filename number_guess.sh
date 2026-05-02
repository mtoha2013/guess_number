#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"













#!/bin/bash

# Variabel untuk koneksi database
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate angka acak di awal
SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))

# Prompt Username
echo "Enter your username:"
read USERNAME

# Cari user di database
#USER_DATA=$($PSQL "SELECT games_played, COALESCE(best_game, 0), username FROM users WHERE username='$USERNAME'")
# Tambahkan sed untuk hapus spasi kosong dari output psql
USER_DATA=$($PSQL "SELECT games_played, COALESCE(best_game, 0), username FROM users WHERE username='$USERNAME'" | sed 's/ //g')
# Cek apakah user sudah pernah main atau belum
if [[ -z $USER_DATA ]]
then
  # Jika user baru
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Masukkan user baru ke database
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Jika user lama, ambil datanya menggunakan IFS
  echo "DEBUG: DATA=$USER_DATA"
  #echo "$USER_DATA" | IFS="|" read GAMES_PLAYED BEST_GAME USERNAME_DB
      # PAKAI CARA INI (Tanpa Pipe |)
    IFS="|" read GAMES_PLAYED BEST_GAME USERNAME_DB <<< "$USER_DATA"
    echo "Welcome back, $USERNAME_DB! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
    #echo "Welcome back, $USERNAME_DB! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Mulai Game
echo "Guess the secret number between 1 and 1000:"
TRIES=0

# Loop game akan berlanjut di sini...

# Menghasilkan angka acak antara 1 dan 100
#SECRET_NUMBER=$(( $RANDOM % 100 + 1 ))

#echo "Guess the secret number between 1 and 100:"

while true
do
  read GUESS
  (( TRIES++ )) # Ini akan menambah angka setiap kali user menebak

  # Cek apakah input adalah angka
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -eq $SECRET_NUMBER ]]
  then
        # 1. Update jumlah permainan (selalu tambah 1)
        UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")

        # 2. Cek apakah harus update best_game
        # Ambil best_game lama
        OLD_BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME'")

        # Jika belum ada record (NULL) atau TRIES sekarang lebih kecil dari rekor lama
        if [[ -z $OLD_BEST_GAME || $TRIES -lt $OLD_BEST_GAME ]]
        then
          UPDATE_BEST=$($PSQL "UPDATE users SET best_game = $TRIES WHERE username = '$USERNAME'")
        fi
    echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

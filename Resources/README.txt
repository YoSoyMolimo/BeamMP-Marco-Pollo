🦇 Marco Pollo - A BeamMP Hide & Seek Mod (v1.0 Beta)

Welcome to Marco Pollo, an asymmetrical game of hide and seek built specifically for BeamMP!

Note: This is a v1.0 Beta release! It has been custom-scripted and is looking for community servers to help test it out. If you find bugs, please report them!

🎮 How to Play

The Seeker (Marco)

Your screen will have a dark vignette, limiting your visibility.

Honk your horn to yell "MARCO!"

If hiders are within hearing distance, their game will force them to respond.

If a hider fails to respond in time, their nametag will be exposed to you through the walls!

Ram or touch a hider's car to tag them! (You must make physical contact).

The Hiders (Pollo)

Hide! You want to stay away from the Seeker.

If you hear the Seeker honk, you will get a prompt on your screen to reply "POLLO!".

You have a limited time (default 5 seconds) to honk your horn in response.

If you reply in time, you stay hidden. If you miss the window, your location is exposed!

Distance matters: If you are far enough away from the Seeker, you won't hear their Marco, meaning you don't have to risk exposing yourself.

🛠️ Server Host Commands (Admins Only)

Type these directly into the in-game chat to configure your lobby:

/mp_start - Randomly assigns one player as the Seeker and starts the game.

/mp_infected - Toggles Infection Mode ON/OFF. (If ON, tagged hiders become additional seekers. If OFF, they become spectators).

/mp_heardist [number] - Changes the max distance (in meters) that the Marco can be heard. Default is 300.

/mp_leaderboard - Prints the total wins per player in the chat.

💻 Installation Instructions for Server Owners

1. Server Installation

Go to your BeamMP Server folder.

Navigate to Resources/Server/.

Create a folder named marcoPollo.

Drop main.lua inside Resources/Server/marcoPollo/.

2. Client Installation

Create a folder named marcoPollo.

Inside it, create this exact folder path: lua/ge/extensions/.

Place marcoPolloClient.lua inside lua/ge/extensions/.

Zip the contents of your top-level marcoPollo folder (the zip should contain the lua folder directly).

Name the zip marcoPollo.zip.

Place marcoPollo.zip into your BeamMP Server's Resources/Client/ folder.
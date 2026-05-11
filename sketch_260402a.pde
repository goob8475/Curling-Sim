//Yes, this is to scale with an actual curling game. I checked the World Curling guidelines. The scale is 1px:2in.
//The values listed here can obviously be changed, but it is advised to keep them very close to what they are initially, otherwise the game is unwatchable.

//CHANGE THESE!
int numRinks = 3;
float iceQuality = 0.009; //Ice quality gets better as this variable gets closer to 0.
float avgSweepStr = 1.01; //should be just barely above 1.
float avgThrowStr = 7;
color team1 = color(0, 0, 255);
color team2 = color(255, 255, 0);

//MAYBE DO NOT CHANGE THESE!
int windowHeight = numRinks * 94; //should be 93.5 for most accurate scaling, but close enough.
float t = 0;
float dt = 0.03;
ArrayList<Rink> ourRinks = new ArrayList<Rink>();
Player[] currTeam = new Player[4];
Rock[] currStones = new Rock[8];

void settings() { //Due to a quirk in the settings, this is required for variable purposes.
    size(900, windowHeight); 
}

void setup() { 
    strokeWeight(3);
    for(int i = 0; i < numRinks; i++) {        
        ourRinks.add(i, new Rink(i, iceQuality));
    }
}

void draw() {
    background(255);
    
    for(Rink thisRink : ourRinks) {
        // for (int i = 0; i < 8; i++) { //collision checks cook the program.
        //     thisRink.stones1[i].checkForCollisions(thisRink);
        //     thisRink.stones2[i].checkForCollisions(thisRink);
        // }
        
        currTeam = (thisRink.whosTurn) ? thisRink.t1 : thisRink.t2; //Depending on whos turn it is, set the current team to be team 1 or team 2.
        currStones = (thisRink.whosTurn) ? thisRink.stones1 : thisRink.stones2;
        if (!currTeam[3].targetSet) currTeam[3].setTarget(); //Set target if not done so already.
        if (!currTeam[0].rockThrown) currTeam[0].chuck(currStones[thisRink.tNum]); //Throw rock if not done so already.
        
        if (currStones[thisRink.tNum].pos.x < 666){ //Before the hog line, sweep the rock.
            currTeam[1].sweep(currStones[thisRink.tNum]);
            currTeam[2].sweep(currStones[thisRink.tNum]);
        }

        if (currTeam[3].targetSet && currTeam[0].rockThrown && currStones[thisRink.tNum].vel.mag() < 0.3) { //Once the rock is close enough to stopping after being thrown, move to the next team's turn.
            currStones[thisRink.tNum].vel.setMag(0);
            currTeam[3].targetSet = !currTeam[3].targetSet;
            currTeam[0].rockThrown = !currTeam[0].rockThrown;
            thisRink.whosTurn = !thisRink.whosTurn; //switch whos turn it is.
            thisRink.turnNumber++;
            thisRink.tNum = floor(thisRink.turnNumber/2); //tNum helps keep track of how many turns have passed, while turnNumber helps keep track of how many rocks have been thrown. A little bit counterintuitive, but oh well.
            for (int i = 0; i < 8; i++) {
                thisRink.stones1[i].rotationVel = 0;
                thisRink.stones2[i].rotationVel = 0;
            }
        }
        
        if (thisRink.tNum > 7) { //after 8 turns reset the rink and continue playing. Usually the play would switch sides (i.e. from right to left) but that is a hassle to code.
            thisRink.updateScore();
            thisRink.resetRink();
        }
        
        thisRink.drawRink();

        for (int i = 0; i < 4; i++) { //drawn afterwards so the text isn't covered up by anything.
            thisRink.t1[i].sayDialogue();
            thisRink.t2[i].sayDialogue();
        }
    }
    t += dt;
}
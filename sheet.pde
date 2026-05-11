class Rink {
    //Fields
    Rock[] stones1 = new Rock[8];
    Rock[] stones2 = new Rock[8];
    Player[] t1 = new Player[4];
    Player[] t2 = new Player[4];
    PVector startPos = new PVector(); //where the hack is located, which is where the players throw the rocks.
    int[] Score = {0, 0}; 
    int rinkNum, rinkStart, rinkMid, rinkEnd; //Which sheet, and its bounds.
    PVector button = new PVector(); //The center of the target, but its curling name.
    float iceQuality; //affects friction
    int turnNumber = 0;
    int tNum; //the turn number that is actually used in practice
    boolean whosTurn; //boolean keeps it simple, since its only team 1 or team 2. team 1 is True, team 2 is False

    Rink(int rNum, float iQ) {
        this.rinkMid = 94 * rNum + 47;
        this.rinkNum = rNum;
        this.button.set(792, this.rinkMid);
        this.startPos.set(36, this.rinkMid);
        this.iceQuality = iQ;
        this.rinkStart = rNum * 94;
        this.rinkEnd = (rNum + 1) * 94;
        
        for (int i = 0; i < 8; i++) {
            stones1[i] = new Rock(team1, this, i);
            stones2[i] = new Rock(team2, this, i);
        }

        t1[0] = new Player(avgThrowStr, team1, this);
        t2[0] = new Player(avgThrowStr, team2, this); //The leads of each team.
        t1[1] = new Player(avgSweepStr, team1, this, "1");
        t2[1] = new Player(avgSweepStr, team2, this, "1");
        t1[2] = new Player(avgSweepStr, team1, this, "2");
        t2[2] = new Player(avgSweepStr, team2, this, "2"); //The sweepers of each team.
        t1[3] = new Player(team1, this);
        t2[3] = new Player(team2, this); //The skips of each team.
        //Note that since all the information is actually different this cannot be done in a for loop, unlike the rocks.
        
        int coinFlip = round(random(0,1));
        whosTurn = (coinFlip == 0) ? true : false; //Who goes first is determined by a coin flip in real curling as well.
    }

    void updateScore() {
        float closest1 = 10000; //arbitrarily large number
        float closest2 = 10000; 
        float[] lengths1 = new float[8];
        float[] lengths2 = new float[8];

        for (int i = 0; i < 8; i++) { //finds the closest two rocks to the button.
            float dist1 = PVector.dist(stones1[i].pos, this.button);
            float dist2 = PVector.dist(stones2[i].pos, this.button);
            lengths1[i] = dist1;
            lengths2[i] = dist2;

            if (dist1 < closest1) {
                closest1 = dist1;
            }
            if (dist2 < closest2) {
                closest2 = dist2;
            }
        }

        lengths1 = sort(lengths1);
        lengths2 = sort(lengths2);
        int dummy = 0;
        float currDist = dummy;

        if (closest1 < closest2) { //when the closest rock has been found, identify which team it belongs to and find how many rocks are between the opponent's closest rock and the button. The scoring team goes first next round. 
            while (currDist < closest2) {
                Score[0]++;
                dummy++;
                currDist = lengths1[dummy];
                whosTurn = true; 
            }
        }
        else if (closest2 < closest1) {
            while (currDist < closest1) {
                Score[1]++;
                dummy++;
                currDist = lengths2[dummy];
                whosTurn = false;
            }
        }
        else {
            //figure out some sort of tiebreaker? idk
        }
    }

    void drawScore() {
        fill(0);
        textSize(33);
        text(Score[0], 875, rinkMid - 7);
        text(Score[1], 875, rinkEnd - 7);
    }

    void resetRink() {
        for(int i = 0; i < 8; i++) { //Resets the rocks to their original positions.
            stones1[i].pos.set(stones1[i].orgPos);
            stones2[i].pos.set(stones2[i].orgPos);
        }
        this.iceQuality *= 1.2;
        this.turnNumber = 0;
        this.tNum = 0;
    }

    void drawRink() { 
        fill(255, 255, 255);
        rect(0, width, this.rinkStart, this.rinkEnd);

        strokeWeight(1);
        fill(255,0,0); //The below is to draw the target, or the "house".
        circle(108, this.rinkMid, 72);
        fill(255);
        circle(108, this.rinkMid, 48);
        fill(0,0,255);
        circle(108, this.rinkMid, 24);
        fill(255);
        circle(108, this.rinkMid, 6);
        fill(255,0,0);
        circle(792, this.rinkMid, 72);
        fill(255);
        circle(792, this.rinkMid, 48);
        fill(0,0,255);
        circle(792, this.rinkMid, 24);
        fill(255);
        circle(792, this.rinkMid, 6);

        for (int i = 36; i <= 108; i += 36) {
            line(i, 0, i, height); //Draws the hack, back, and tee lines, which denote the line where throwers start as well as the farthest rocks are allowed in play, the top of the house, and the button respectively
        }
        for (int i = 864; i >= 792; i -= 36) {
            line(i, 0, i, height); //The exact same thing, but the other side of the sheet.
        }

        line(36, this.rinkMid, 864, this.rinkMid ); //The center line.
        strokeWeight(3);
        line(234, 0, 234, height); //The hog line, stones must pass this line to be considered in play.
        line(666, 0, 666, height); //Number was not intentional. :)

        line(0, rinkStart, width, rinkStart);
        line(0, rinkEnd, width, rinkEnd);

        strokeWeight(1);

        for (int i = 0; i < 8; i++) {
            stones1[i].drawRock();
            stones2[i].drawRock();
        }

        for (int i = 0; i < 4; i++) {
            t1[i].drawPlayer();
            t2[i].drawPlayer();
        }

        drawScore();

    }
}
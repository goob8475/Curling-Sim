class Player {
    //Fields
    String playerType; //sweeper, lead, skip
    float sweepStrength, throwStrength;
    color teamCol;
    Player[] ourGuys;
    PVector pos, orgPos;
    PVector vel = new PVector(1,1); //needs values or else it will always be 0 when trying to set magnitudes n stuff.
    Rink thisRink;
    String[] yappertron = loadStrings("speak.txt");
    String spoken = yappertron[int(random(2, yappertron.length))];;
    float speakDelay = t + random(70, 150);
    float currTime = 0;
    boolean targetSet = false, rockThrown = false;

    //Constructors
    Player(float th, color t, Rink r) { //The lead, or thrower.
        this.playerType = "Lead";
        this.throwStrength = th;
        this.teamCol = t;
        this.thisRink = r;
        this.pos = new PVector(random(10, 26), random(this.thisRink.rinkStart + 10, this.thisRink.rinkEnd - 10));
        this.orgPos = this.pos.copy();
        ourGuys = (t == team1) ? thisRink.t1 : thisRink.t2;
    }

    Player(float sw, color t, Rink r, String n) { //The sweepers.
        this.playerType = "Sweeper " + n; //Sweeper 1 or 2, used to determine which one should go on each side of the stone.
        this.sweepStrength = sw;
        this.teamCol = t;
        this.thisRink = r;
        this.pos = new PVector(random(10, 26), random(this.thisRink.rinkStart + 10, this.thisRink.rinkEnd - 10));
        this.orgPos = this.pos.copy();
        ourGuys = (t == team1) ? thisRink.t1 : thisRink.t2;
    }

    Player(color t, Rink r) { //The skip, or person who decides where the rock should be thrown.
        this.playerType = "Skip";
        this.teamCol = t;
        this.thisRink = r;
        this.pos = new PVector(random(10, 26), random(this.thisRink.rinkStart + 10, this.thisRink.rinkEnd - 10));
        this.orgPos = this.pos.copy();
        ourGuys = (t == team1) ? thisRink.t1 : thisRink.t2;
    }

    //Side note: usually, every player on the team throws and sweeps at some point. However, doing this is a lot simpler and still provides a reasonably accurate analog to real curling.

    void sweep(Rock thrown) {//lowers friction and changes rotationVel (to an extent), used for sweepers
        if (this.playerType.equals("Sweeper 1")) { //put sweepers on either side of the rock.
            this.pos.set(thrown.pos.x + 3, thrown.pos.y + 10);
        }
        else {
            this.pos.set(thrown.pos.x + 3, thrown.pos.y - 10);
        }
        
        if (thrown.whichRink.iceQuality > 0.01){ //since past a certain point sweeping won't really help make the ice any smoother or anything anyways.
            thrown.whichRink.iceQuality /= this.sweepStrength;
        }

        if (ourGuys[3].pos.y > thisRink.rinkMid) { //depending on where the skip is, curl a certain direction very subtly.
            thrown.rotationVel += (this.sweepStrength * 0.00001);  
        }   
        else {
            thrown.rotationVel -= (this.sweepStrength * 0.00001);
        }
        
    }

    void chuck(Rock toBeThrown) { //throw the rock.
        float force = this.throwStrength + random(-1, 1); //throws are not exactly consistent in real life either.
        this.pos.set(thisRink.startPos);
        toBeThrown.pos.set(this.pos.x + 15, this.pos.y);
        float initSpeed = force;
        PVector thatWay = PVector.sub(ourGuys[3].pos, this.pos);
        toBeThrown.rotationVel = (-1 * thatWay.y / random(1500, 2000));
        this.vel.setMag(initSpeed);
        this.vel.setHeading(thatWay.heading());
        toBeThrown.vel.set(this.vel);
        rockThrown = true;
    }

    // void move() { //not finished.
    //     this.pos.add(this.vel);
    // }

    void setTarget() {//used for skips, where the lead aims towards
        float lowest = 10000;
        int rockIndex = -1; //dummy for now, since it will be given a value later but Processing doesn't like it having no value
        Rock[] stoneArray = new Rock[8];

        if (teamCol == team1) {
            stoneArray = thisRink.stones2;
        }
        else {
            stoneArray = thisRink.stones1;
        }

        for (int i = 0; i < 8; i++) { //figures out the closest enemy rock to the button.
            float far = PVector.dist(stoneArray[i].pos, thisRink.button);
            if (far < lowest) {
                lowest = far;
                rockIndex = i;
            }
        }

        if (lowest < 48) { //if there is a rock close enough to the button, try to knock it out (given collision exists). Otherwise, just try and get it dead center.
            this.pos.set(stoneArray[rockIndex].pos.x + 2, stoneArray[rockIndex].pos.y + (20 * (random(-1, 1)))); 
        }
        else {
            this.pos.set(thisRink.button.x + 2, thisRink.button.y + (20 * random(-1, 1)));   
        }
        
        targetSet = true;
    }

    void sayDialogue() { //Friendly banter.   
        if (t > speakDelay) {
            if (currTime == 0) currTime = t;
            if (currTime > t - 5) {
                textAlign(LEFT); 
                textSize(15);
                fill(0);
                text(spoken, this.pos.x, this.pos.y-10);
            }
            else {
                speakDelay = t + random(70, 150);
                spoken = yappertron[int(random(2, yappertron.length))];
                currTime = 0;
            }
        }
    }

    // void sayThis(int i) { //tried to make players say "good curling" after the game. feel free to try and get that to work
    //     if (currTime == 0) currTime = t;
    //     if (currTime > t - 5) {
    //         textAlign(LEFT);
    //         textSize(15);
    //         fill(0);
    //         text(yappertron[i], this.pos.x, this.pos.y-10);
    //     }
    //     else currTime = 0;
    // }

    // void fallOver() { //not finished.

    // }

    void drawPlayer() {
        stroke(1);
        fill(255 - red(teamCol), 255 - blue(teamCol), 255 - green(teamCol)); //Should technically be the inverse of the rock colour. For some reason is not. I like it anyways.
        circle(this.pos.x, this.pos.y, 10);
        textSize(10);
        fill(0);
        textAlign(CENTER);
        text(this.playerType, this.pos.x, this.pos.y+12);
    }
}
class Rock {
    //Fields
    color TeamCol;
    PVector pos, orgPos;
    PVector vel = new PVector();
    float rotationVel;
    float distFromCenter;
    Rink whichRink;
    float rockDiam = 18 / PI;
    float rockRad = rockDiam / 2;

    Rock(color c, Rink r, int rNum) { //Constructor
        if(c == team1) {
            this.pos = new PVector(rockDiam * rNum + rockRad, r.rinkStart + rockRad);
        }
        else {
            this.pos = new PVector(rockDiam * rNum + rockRad, r.rinkEnd - rockRad);
        }
        
        this.orgPos = new PVector(this.pos.x, this.pos.y);
        this.TeamCol = c;
        this.whichRink = r;
    }

    // void checkForCollisions(Rink r) { //collision detection kept breaking the program, so it must be shelved for now. :(
    //     for (int i = 0; i < 8; i++) {
    //         if (PVector.dist(this.pos, r.stones1[i].pos) < rockDiam) {
    //             this.collide(r.stones1[i]);
    //         }
    //         if (PVector.dist(this.pos, r.stones2[i].pos) < rockDiam) {
    //             this.collide(r.stones2[i]);
    //         }
    //     }
    // }

    // void collide(Rock victim) { //taken from the billiards program.
    //     PVector initV = victim.pos.sub(this.pos);

    //     initV.normalize();

    //     float k = this.vel.dot(initV) - victim.vel.dot(initV);
    //     PVector kV = PVector.mult(initV, k);
    //     victim.vel.add(kV);
    //     this.vel.sub(kV);

    //     PVector V2r = PVector.mult(initV, rockDiam);
    //     victim.pos = PVector.add(this.pos, V2r);
    // }

    void move() {
        this.pos.add(this.vel);
        this.vel.mult(1 - whichRink.iceQuality); //this is done to make calculations easier, ensuring that things don't becoem weird or negative or anything.
        this.vel.y += rotationVel; //instead of actually rotating and calculating theta and trig and whatever, this is a simple enough substitute.
        
        if(this.pos.x > 864 || this.pos.y > (this.whichRink.rinkEnd - this.rockRad) || this.pos.y < (this.whichRink.rinkStart + this.rockRad)) { //If the rock goes past the hack line, or leaves the bounds of the rink, bring it back.
            this.vel.setMag(0);
            this.pos.set(this.orgPos);
        }
    }

    float checkDistanceFromCenter() {
        return PVector.dist(whichRink.button, this.pos);
    }

    void drawRock() {
        move();
        fill(this.TeamCol);
        circle(pos.x, pos.y, rockDiam);
    }
}
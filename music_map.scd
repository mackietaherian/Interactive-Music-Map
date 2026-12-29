/*
Interactive Music Map
Mackie Taherian, Algorithmic Computer Music (CPSC 431), Yale University, fall 2023

Boot the server first (Cmd+B on Mac, Ctrl+B on Windows and Linux).
Then click inside the big block below and press Cmd+Return or Ctrl+Enter.
Requires sc3-plugins (for MdaPiano). See README.md and CREDITS.md.
*/

(

//this program creates a map that is randomly populated with different geographic features, like rocks, ponds, and trees. Also, there's a little bird that flies around!
//as the mouse cursor approaches these features, layers of music will fade in according to the feature and your relative distance from it
//it's as if you are walking through a world and hearing the sounds of nature around you
//the closer you get to a feature, the louder its track is, and the more layers associated with that feature join in
//the rock has 3 layers, the tree has 2, the pond has 2, and the bird has 1
//the song is based on the jellyfloat cave from pikmin 2

var distFromPoint;
var window;
var c;
var terminate;
var numRocks;
var numTrees;
var numPonds;
var iterationCapabilities;
var createFeature;
var plotFeature;
var totalFeatureCount;
var createRock;
var createTree;
var createPond;
var createBird;

var birdX;
var birdY;
var birdDirection;


~featureArray = [];

//1440 across
//900 upwards
distFromPoint =
{
	arg mCoordX, mCoordY, ref1, ref2;
	var dist;
	dist = (mCoordX - ref1).pow(2);
	dist = dist + (mCoordY - ref2).pow(2);
	dist = sqrt(dist);
	dist
};
//call this function to find the distance of any given point from the mouse cursor

totalFeatureCount = 0;
//this tracks the total number of features that generate on the map

window = Window("Buttons", Rect(0, 0, 1440, 900));
~bgColor = [1, 2, 3, 4].choose;
switch(~bgColor)
{1}
{
	window.view.background_(Color.new255(194, 158, 87));
	//sandalwood
}
{2}
{
	window.view.background_(Color.new255(218, 193, 124));
	//sand
}
{3}
{
	window.view.background_(Color.new255(143,151,121));
	//sage
}
{4}
{
	window.view.background_(Color.new255(156, 155, 154));
	//soft gray
};
//I thought randomized color backgrounds would be kinda cute

~v = CompositeView.new(window, Rect(0, 0, 1440, 900));
~f = CompositeView.new(window, Rect(0, 0, 1440, 900)); //this is for the bird flight path
(StaticText.new(~v,Rect(720,360,100,100)).string_("C")).font = Font("Comic Sans MS", 10);
//had to subtract 90 from y coord to force the text box into the correct position
//also, we LOVE comic sans!

b = Bus.control(s, 1);
c = Bus.control(s, 1);
~mx = {MouseX.kr(0, Window.screenBounds.width).round}.play(s, b, 1);
~my = {MouseY.kr(0, Window.screenBounds.height).round}.play(s, c, 2);
//bus for the mouse tracking


//for testing purposes, clicking on the map causes it to print out the mouse's current coordinates
~v.mouseDownAction =
{
	arg view, x, y, modifiers, buttonNumber, clickCount;
	[b.getSynchronous, c.getSynchronous].postln;
};


createFeature =
{
	arg featureType;
	var xcoord, ycoord, arrDummy;
	xcoord = rrand(50, 1390);
	ycoord = rrand(60, 850);
	arrDummy = [featureType, xcoord, ycoord];
	~featureArray = ~featureArray ++ [arrDummy];
};
//picks a random location and passes that into the feature array along with the feature type that was already passed in

//here are the synthdefs for the rock/mountain feature, which is percussion centric
//the synthdefs come from other SuperCollider users, mostly the SCLOrkSynths collection. See CREDITS.md for the original authors. Thank you to all of them <3
SynthDef("kick1",
	{
	arg out = 0, amp = 0.5, sinFreq = 60, glissf = 0.9, att = 0.01, rel = 0.45, pan = 0;
	var gliss = XLine.kr(sinFreq, sinFreq*glissf, rel);
	var snd = SinOsc.ar(gliss);
	var env = Env.perc(att, rel).kr(doneAction: 2);
	snd = snd * env * amp;
	Out.ar(out, Pan2.ar(snd, pan));
	},
).add;

//originally clapOto309
SynthDef("typewriter", {
	arg out = 0, amp = 0.1, pan = 0;
	var env1, env2, snd, noise1, noise2;

	env1 = Env.new(
		levels: [0, 1, 0, 1, 0, 1, 0, 1, 0],
		times: [0.001, 0.013, 0, 0.01, 0, 0.01, 0, 0.03],
		curve: [0, -3, 0, -3, 0, -3, 0, -4]
	).ar;
	env2 = Env.new(
		levels: [0, 1, 0],
		times: [0.02, 0.3],
		curve: [0, -4]
	).ar(doneAction: 2);

	noise1 = WhiteNoise.ar(env1);
	noise1 = HPF.ar(noise1, 600);
	noise1 = BPF.ar(noise1, 2000, 3);

	noise2 = WhiteNoise.ar(env2);
	noise2 = HPF.ar(noise2, 1000);
	noise2 = BPF.ar(noise2, 1200, 0.7, 0.7);

	snd = noise1 + noise2;
	snd = snd * 2;
	snd = snd.softclip * amp;

	Out.ar(out, Pan2.ar(snd, pan));
},

).add;

//originally clapElectro
SynthDef("firecracker", {
    arg
	//Standard Arguments
	out = 0, amp = 0.5, pan = 0, att = 0.02, rel = 0.2, curve = -4,
	//Other Controls: mix is 0 - 1, fadeTime is a fraction of noise1's length.
	mix = 0.6, fadeFreq = 4000, fadeTime = 0.52;

    var env1, env2, snd, noise1, noise2;

    // noise 1: four short repeats
    env1 = Env.new(
            levels: [0, 1, 0, 0.9, 0, 0.7, 0, 0.5, 0],
            times: [att / 20, 0.009, 0, 0.008, 0, 0.01, 0, 0.03],
            curve: [0, curve, 0, curve, 0, curve, 0, curve]
        ).kr;

    noise1 = WhiteNoise.ar(env1);
	noise1 = HPF.ar(in: noise1, freq: 600);
    noise1 = LPF.ar(
		    in: noise1,
		    freq: XLine.kr(start: 7200, end: fadeFreq, dur: fadeTime * 0.058)
	    );
    noise1 = BPF.ar(in: noise1, freq: 1620, rq: 3);

    // noise 2: one longer single burst
	env2 = Env.perc(attackTime: att, releaseTime: rel, curve: [0, curve]).kr;

    noise2 = WhiteNoise.ar(env2);
    noise2 = HPF.ar(in: noise2, freq: 1000);
    noise2 = LPF.ar(in: noise2, freq: 7600);
    noise2 = BPF.ar(in: noise2, freq: 1230, rq: 0.7);

	//Mixing
	snd = Mix.ar((mix * noise1) + ((1 - mix) * noise2));
	snd = (snd * 2).softclip;
	snd = snd * amp;

	DetectSilence.ar(in: snd, doneAction: 2);

    Out.ar(out, Pan2.ar(snd, pan));
},
).add;

//these create functions create Pbinds at the location that is passed in
createRock =
{
	arg xcoord, ycoord;
	var rockBindA, rockBindB, rockBindC;

//the first layer can be heard from the farthest away. Each subsequent layer fades in as you get closer
	rockBindA = Pbind(
		\instrument, "kick1",
		\dur, Pseq([0.25, Rest(0.75)], inf),
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 250,
					{distance = 250}, {});
				output = 250 - distance;
				output = output / 250;
				output
			}
		)) / (numRocks / 8)

	).play;

	rockBindB = Pbind(
		\instrument, "typewriter",
		\dur, Pseq([Rest(0.25), 0.25], inf),
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 175,
					{distance = 175}, {});
				output = 175 - distance;
				output = output / 175;
				output
			}
		)) / (numRocks * 10)

	).play;

	rockBindC = Pbind(
		\instrument, "firecracker",
		\rq, 1,
		\dec, 0.3,
		\att, 0.02,
		\rel, 0.6,
		\dur, Pseq([Rest(0.5), 0.5], inf),
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 100,
					{distance = 100}, {});
				output = 100 - distance;
				output = output / 100;
				output
			}
		)) / numRocks

	).play;
};

//here are the synths for the tree
SynthDef(\FMRhodes1, {
    arg
    // standard meanings
    out = 0, freq = 440, gate = 1, pan = 0, amp = 0.1, att = 0.001, rel = 1, lfoSpeed = 4.8, inputLevel = 0.2,
    // all of these range from 0 to 1
    modIndex = 0.2, mix = 0.2, lfoDepth = 0.1;

    var env1, env2, env3, env4;
    var osc1, osc2, osc3, osc4, snd;

    env1 = Env.perc(att, rel * 1.25, inputLevel, curve: \lin).kr;
    env2 = Env.perc(att, rel, inputLevel, curve: \lin).kr;
    env3 = Env.perc(att, rel * 1.5, inputLevel, curve: \lin).kr;
    env4 = Env.perc(att, rel * 1.5, inputLevel, curve: \lin).kr;

    osc4 = SinOsc.ar(freq) * 6.7341546494171 * modIndex * env4;
    osc3 = SinOsc.ar(freq * 2, osc4) * env3;
    osc2 = SinOsc.ar(freq * 30) * 0.683729941 * env2;
    osc1 = SinOsc.ar(freq * 2, osc2) * env1;
    snd = Mix((osc3 * (1 - mix)) + (osc1 * mix));
  	snd = snd * (SinOsc.ar(lfoSpeed).range((1 - lfoDepth), 1));

    snd = snd * Env.asr(0, 1, 0.1).kr(gate: gate, doneAction: 2);
    snd = Pan2.ar(snd, pan, amp);

    Out.ar(out, snd);
},
).add;

SynthDef(\piano_MDA, {
	//Piano synth based on Mda Plugin
    |out = 0, freq= 440, gate= 1, vel= 80, decay= 0.8, release= 0.8, hard= 0.4, velhard= 0.8, muffle= 0.8, velmuff= 0.8, velcurve= 0.8, stereo= 0.2, tune= 0.5, random= 0.1, stretch= 0.1, sustain= 0, mul= 1, add= 0, amp = 0.5|
    var snd;
    snd = MdaPiano.ar(freq, gate, vel, decay, release, hard, velhard, muffle, velmuff, velcurve, stereo, tune, random, stretch, sustain, mul, add);
    snd = snd * EnvGen.kr(Env.asr(0, 1, 0.1), gate, doneAction: 2);
    Out.ar(out, snd * amp);
}).add;

createTree =
{
	arg xcoord, ycoord;
	var treeBindA, treeBindB;

	treeBindA = Pbind(
		\instrument, \FMRhodes1,
		\rez, 2,
		\vibrato, 10,
		\att, 1,
		\dec, 1,
		\sus, 1,
		\rel, 0.2,
		\midinote, Pseq([62, 55, 60, 53, 43, 48, 52, 62, 55, 60, 53, 43, 48, 52], inf),
		\dur, 0.25,
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 150,
					{distance = 150}, {});
				output = 150 - distance;
				output = output / 150;
				output
			}
		)) / (numTrees / 32)

	).play;

	treeBindB = Pbind(
		\instrument, \piano_MDA,
		\midinote, 48,
		\dur, 0.25,
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 50,
					{distance = 50}, {});
				output = 50 - distance;
				output = output / 50;
				output
			}
		)) / (numTrees * 2)

	).play;
};

//here are the synths for the pond
SynthDef(\cheapPiano1, {
	arg
	//Standard values
	out = 0, freq = 440, amp = 0.1, att = 0.001, rel = 1, pan = 0,
	//These range from 0 to 1
	tone = 0.25, hollowness = 0;

	var hammer, snd, delay, tonefreq, env;

	env = Env.perc(att, rel, amp * 4, -1).ar(doneAction: 2);

	// Delay line times: freq, freq - 4 cents, freq + 3 cents. In the original this was done by converting freq to midi.
	delay = (1 / (freq * [2.pow(-0.04/12), 1, 2.pow(0.03/12)]));
	tonefreq = tone.linlin(0, 1, 1000, 5000);

	hammer = Decay2.ar(
		in: Impulse.ar(0.001),
		attackTime: 0.008,
		decayTime: 0.04,
		mul: LFNoise2.ar(freq: amp.linlin(0, 1, tonefreq, 2 * tonefreq), mul: 0.25)
	); //Try LFNoise1, LFNoise0, or even LFClipNoise above for a slightly grainier sound.

	snd = CombL.ar(hammer, delay, delay, 50 * amp);
	snd = HPF.ar(snd, hollowness.linlin(0, 1, 50, 1000));
	snd = snd * env;
	snd = Limiter.ar(snd);
	Out.ar(out, Pan2.ar(snd, pan));
	},
).add;

createPond =
{
	arg xcoord, ycoord;
	var pondBindA, pondBindB;

	pondBindA = Pbind(
		\midinote, Pseq([
			57, 57, 60, 64, 67, 69, 64,
			Rest(), 59, 57, 59, 60, 57, 52, 59,
			57, 59, 60, 57, 64, 62,
			64, 62, 64, 57, 59, 60, 52, 59
		], inf),
		\dur, Pseq([
			1.25, 0.25, 0.25, 0.25, 0.5, 0.25, 4.25,
			Rest(0.25), 0.25, 0.25, 0.25, 0.25, 0.25, 0.5, 5,
			0.75, 0.25, 0.75, 0.25, 0.75, 4.25,
			0.25, 0.5, 0.25, 0.5, 0.25, 0.5, 0.25, 4.5
		], inf),
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 200,
					{distance = 200}, {});
				output = 200 - distance;
				output = output / 200;
				output
			}
		)) / numPonds

	).play;

	pondBindB = Pbind(
		\instrument, \cheapPiano1,
		\midinote, Pseq([
			Rest(),
			Rest(), 76, 76, 76, Rest(), 76, 76, 76, Rest(),
			Rest(),
			Rest(), 71, 71, 71, Rest(), 71, 71, 71, Rest(),
			Rest(),
			Rest(), 74, 74, 74, Rest(), 74, 74, 74, Rest(),
			Rest(),
			Rest(), 71, 71, 71, Rest(), 71, 71, 71, Rest()



		], inf),
		\dur, Pseq([
			Rest(3.5),
			Rest(0.25), 0.25, 0.25, 0.5, Rest(0.25), 0.25, 0.25, 0.5, Rest(1),
			Rest(3.5),
			Rest(0.25), 0.25, 0.25, 0.5, Rest(0.25), 0.25, 0.25, 0.5, Rest(1),
			Rest(3.5),
			Rest(0.25), 0.25, 0.25, 0.5, Rest(0.25), 0.25, 0.25, 0.5, Rest(1),
			Rest(3.5),
			Rest(0.25), 0.25, 0.25, 0.5, Rest(0.25), 0.25, 0.25, 0.5, Rest(1)
		], inf),
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, xcoord, ycoord);

				if (distance > 50,
					{distance = 50}, {});
				output = 50 - distance;
				output = output / 50;
				output
			}
		)) / (numPonds * 2)

	).play;
};
createBird =
{
	var birdBind;

	birdBind = Pbind(
		\midinote, Pseq([79, 83, 93, 86, 91, 84, 74, 79, 83, 93, 86, 91, 84, 74], inf),
		\dur, 0.25,
		\amp,
		(Pfunc(
			{
				var distance, output;
				distance = distFromPoint.value(b.getSynchronous, c.getSynchronous, birdX, birdY);

				if (distance > 350,
					{distance = 350}, {});
				output = 350 - distance;
				output = output / 350;
				output
			}
		)) / 4

	).play;
};

//this function plots the letter that represents a feature
plotFeature =
{
	arg featureInstance;
	var featureType, xcoord, ycoord;

	featureType = featureInstance[0];
	xcoord = featureInstance[1];
	ycoord = featureInstance[2];


	switch(featureType)
	{"rock"}
	{
		var rocky;
		rocky = StaticText.new(~v,Rect(xcoord, (900 - ycoord) - 100, 100,100)).string_("M");
		rocky.font = Font("Comic Sans MS", 30);
		rocky.stringColor = Color.new255(69, 59, 56);
		//The 900 minus mirrors the y-coordinate across the screen
		//This is necessary because the composite view reads from upper left while the window
		//reads from bottom left. This has to be flipped to match the sound coordinate
		createRock.value(xcoord, ycoord);
	}
	{"tree"}
	{
		var treety;
		treety = StaticText.new(~v,Rect(xcoord, (900 - ycoord) - 100, 100,100)).string_("+");
		treety.font = Font("Comic Sans MS", 30);
		treety.stringColor = Color.new255(17, 128, 63);
		createTree.value(xcoord, ycoord);
	}
	{"pond"}
	{
		var pondy;
		pondy = StaticText.new(~v,Rect(xcoord, (900 - ycoord) - 100, 100,100)).string_("O");
		pondy.font = Font("Comic Sans MS", 30);
		pondy.stringColor = Color.new255(84, 138, 204);
		createPond.value(xcoord, ycoord);
	}
	{"bird"}
	{
		var birdy;
		~f.bounds = Rect(xcoord, ycoord, 100, 100);
		birdy = StaticText.new(~f,Rect(0, 0, 100, 100)).string_("B");
		birdy.font = Font("Comic Sans MS", 15);
		birdy.stringColor = Color.new255(166, 55, 55);
		birdX = xcoord;
		birdY = ycoord;
		createBird.value;
//the way the bird functions are set up is due to the fact that the bird's position changes, and it operates on a different composite view layer than the other messages
	};
};









birdDirection = 0;
AppClock.sched(0.0,
	{ arg time;
	~f.bounds = Rect(birdX, (900 - birdY) - 100, 100,100);
	if (birdX > 1390, {birdDirection = 1}, {});
	if (birdX < 50, {birdDirection = 0}, {});
	if (birdDirection == 0, {birdX = birdX + 10}, {birdX = birdX - 10});
	0.1;
});
//this helps manage the movement of the bird back and forth. I decided to keep it to a simple back and forth path since it's easier to intuitively see how it changes the song, and keeping it limited to a horizontal line makes it matter more where the bird starts


//here is where I play God, and shape the world to my whims
//ie, fill the world with rocks and trees and ponds
iterationCapabilities = [3, 4, 5, 6, 7];
numRocks = iterationCapabilities.choose;
("I expect this many rocks: " ++ numRocks).postln;
totalFeatureCount = totalFeatureCount + numRocks;
i = 0;
while {i < numRocks}
{
	"add one rock".postln;
	createFeature.value("rock");
	i = i + 1;
};

iterationCapabilities = [5, 6, 7, 8, 9, 10, 11, 12, 13, 14];
numTrees = iterationCapabilities.choose;
("I expect this many trees: " ++ numTrees).postln;
totalFeatureCount = totalFeatureCount + numTrees;
i = 0;
while {i < numTrees}
{
	"add one tree".postln;
	createFeature.value("tree");
	i = i + 1;
};

iterationCapabilities = [4, 5, 6, 7];
numPonds = iterationCapabilities.choose;
("I expect this many ponds: " ++ numPonds).postln;
totalFeatureCount = totalFeatureCount + numPonds;
i = 0;
while {i < numPonds}
{
	"add one pond".postln;
	createFeature.value("pond");
	i = i + 1;
};

//I create only one bird per map, always
totalFeatureCount = totalFeatureCount + 1;
"add one bird".postln;
createFeature.value("bird");





//here we can see all the arrays and their positions
~featureArray.postln;
i = 0;
while {i < totalFeatureCount}
{
	("plotting " ++ ~featureArray[i]).postln;
	plotFeature.value(~featureArray[i]);
	i = i + 1;
};
//and we can see each feature on a separate line as it is plotted



//this function is called when it's time to destroy the world, just like the great deluge
//except this time, there's no noah, is there? sorry everyone. bye forever
terminate =
{
	p.stop;
	q.stop;
	s.freeAll;
	CmdPeriod.run;
};

//and this pulls up the window once everything is set up
window.front;
window.onClose = terminate;
//closing the window kills everything. you monster.

)

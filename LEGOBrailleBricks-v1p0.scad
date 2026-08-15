/* LEGO Braille Bricks
   by Lyl3

Create LEGO compatible bricks with Braille letter pattern made out of the studs on the top instead of having 2x4 grid of studs.

This code is published at:
https://www.thingiverse.com/thing:6237635
and
https://www.printables.com/model/595238
licensed under the Creative Commons - Attribution - Share Alike license (CC BY-SA 3.0)

V0.0 - working code copied from LEGO Text Bricks
V0.1 - broken code working out basic structures and algorithms
V0.2 - basic structures and algorithms worked out, code works but has bugs
V0.3 - basic code works
V0.4 - added code patterns for all the supported characters
V0.5 - added code to select from 2 modes for the latin characters
V0.6 - added code for additional characters
V0.7 - code for numbers is improved
V0.8 - ord function isn't supported on Thingiverse customizer, so processing of input characters is completely different and based on the search function instead
V1.0 - ready for publication
V1.1 - added vowel/consonant sets and smooth Braille pimples
*/

/*
   Set default brick to be #3020 4x2x1 
*/

use <Roboto-Black.ttf>

/* [Basic Parameters] */

// Brick height (specified in LEGO height units: 3 is normal brick height, 1 is plate height).
brickHeight = 1; // [1:1:18]

// Choose a ready-to-render letter set, or Custom to use custom_letters.
letter_set = "Vowels"; // [Vowels,Consonants,Custom]

// Letters for Custom mode. Enter a caret symbol (^) to start a new column of bricks.
custom_letters = "Braille^Bricks";

// Lowercase input produces uppercase labels without separate capital-prefix bricks.
vowel_letters = "aeiouy";
consonant_letters = "bcdfg^hjklm^npqrs^tvwx^z";
brick_letters = letter_set == "Vowels" ? vowel_letters :
                letter_set == "Consonants" ? consonant_letters :
                custom_letters;
// Print only the selected letter or number, without showing the alternative
// character that shares its Braille pattern.
text_mode = 0; // [0:single, 1:both]

/* [Advanced parameters] */

// Tolerance to account for 3D printing inaccuracies (mm). This decreases the sizes of all vertical surfaces (brick walls, studs, under-tubes, and under-studs) to provide a looser fit. It is equivalent to a negative horizontal expansion setting in the Cura slicer. You might want to decrease this for bricks that are only 1 unit wide without under-studs as they will be naturally looser fitting than other bricks. The best setting is printer/filament dependent so the default is set to zero on the assumption that your printer/filament settings are well tuned. 
tolerance = 0.00; // [-0.1:0.01:0.1]

// Resolution of circles. 50 fragments is more than enough for such a small cylinders unless the model will be later scaled up
numberFragments = 50;                 // [6:1:100] 
$fn = numberFragments;

/* [Advanced parameters: Override LEGO dimensions] */

// X and Y dimension of one brick unit (mm)
UNIT_LENGTH = 8; // [0.8:0.01:80]

// plate height (a standard brick is 3 times this height) (mm)
PLATE_HEIGHT = 3.2; // [0.32:0.01:32]

// thickness of brick roof (mm)
ROOF_THICKNESS = 1; // [0.1:0.01:10]

// thickness of brick outer wall as in the original 1.5 mm wall without nubs (mm)
WALL_THICKNESS = 1.5; // [0.15:0.01:15]

// diameter of the studs (solid cylinders) on top of a brick (mm)
STUD_DIAMETER = 4.8; // [0.48:0.01:48]

// height of the studs (solid cylinders) on top of a brick (mm)
STUD_HEIGHT = 1.8; // [0.18:0.01:18]

// Braille dots are smooth ellipsoidal hemispheres. These aliases retain the
// original model's familiar stud dimensions while making their purpose clear.
BRAILLE_DOT_DIAMETER = STUD_DIAMETER;
BRAILLE_DOT_HEIGHT = STUD_HEIGHT;

// outer diameter of the under-tubes (hollow cylinders) on the underside of bricks with length > 1 and width > 1 (mm)
UNDERTUBE_OUTER_DIAMETER = 6.41; // [0.64:0.01:64.1]

// inner diameter of the under-tubes (hollow cylinders) on the underside of bricks with length > 1 and width > 1 (mm)
UNDERTUBE_INNER_DIAMETER = 4.8; // [0.48:0.01:48]

// diameter of the under-studs (solid cylinders) on the underside of bricks with length = 1 or width = 1 (mm)
UNDERSTUD_DIAMETER = 1.6; // [0.16:0.01:16]

// the necessary play between bricks so that they fit together
PLAY = 0.2; // [0.02:0.01:2]

/* [Hidden] */

fudge = 0.01;               // Amount to expand some dimensions to ensure manifold model

// Brick length (specified in number of studs).
brickLength = 4; // [1:1:48]
brickXSpacing = brickLength*UNIT_LENGTH+2;

// Brick width (specified in number of studs).
brickWidth = 2;  // [1:1:48]
brickYSpacing = brickWidth*UNIT_LENGTH+2;

// Studs on top of the brick?
withStuds = "yes"; // [yes,no]
createStuds = (withStuds=="yes") ? true : false;

// Under-studs on underneath of skinny bricks? Skinny bricks that are only one unit wide have smaller solid cylinders (under-studs) underneath instead of the usual hollow cylinders. These have a tiny footprint and may not stick to the build-plate, so you may want to avoid printing them.
withUnderStuds = "no"; // [yes,no]
createUnderStuds = (withUnderStuds=="yes") ? true : false;

// A nice clean font with thick glyphs, good for 3D printing
fontName = "Roboto:style=Black";

// The base size of the text on all sides (can be scaled down in the text parameters section).
textSize = 5.0; // [1:0.05:10]

// Spacing between letters. (ratio: 1 is normal spacing of the font) It's better to have this a little higher for this application.
letterSpacing = 1.05;  // [0.9:0.01:2.0]

braillePrefixes = [
  ["noprefix"],
  ["Cap",[0,0,0,0,0,1]],
  ["Num",[0,0,0,0,1,0]],
  ["#",[0,0,1,1,1,1]]];

/* 
Thingiverse customizer can't handle these characters even in comments
so the chr function must be used to enter them
*/
specialCharacters = chr([215, 247]);
//echo("Special characters:", specialCharacters);  // Uncomment to see what the characters are

charIDs = str("^ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz1234567890,;:.!?'#+-=", specialCharacters, " ");
  
brailleAlphabet = [
          ["^",                      ], // First the special character assigned to make  a new line
          ["A","A  1",1,[1,0,0,0,0,0]], // Then the upper case letters
          ["B","B  2",1,[1,1,0,0,0,0]],
          ["C","C  3",1,[1,0,0,1,0,0]],
          ["D","D  4",1,[1,0,0,1,1,0]],
          ["E","E  5",1,[1,0,0,0,1,0]],
          ["F","F  6",1,[1,1,0,1,0,0]],
          ["G","G  7",1,[1,1,0,1,1,0]],
          ["H","H  8",1,[1,1,0,0,1,0]],
          ["I","I  9",1,[0,1,0,1,0,0]],
          ["J","J  0",1,[0,1,0,1,1,0]],
          ["K","K",   1,[1,0,1,0,0,0]],
          ["L","L",   1,[1,1,1,0,0,0]],
          ["M","M",   1,[1,0,1,1,0,0]],
          ["N","N",   1,[1,0,1,1,1,0]],
          ["O","O",   1,[1,0,1,0,1,0]],
          ["P","P",   1,[1,1,1,1,0,0]],
          ["Q","Q",   1,[1,1,1,1,1,0]],
          ["R","R",   1,[1,1,1,0,1,0]],
          ["S","S",   1,[0,1,1,1,0,0]],
          ["T","T",   1,[0,1,1,1,1,0]],
          ["U","U",   1,[1,0,1,0,0,1]],
          ["V","V",   1,[1,1,1,0,0,1]],
          ["W","W",   1,[0,1,0,1,1,1]],
          ["X","X",   1,[1,0,1,1,0,1]],
          ["Y","Y",   1,[1,0,1,1,1,1]],
          ["Z","Z",   1,[1,0,1,0,1,1]],
          ["A","A  1",0,[1,0,0,0,0,0]], // Then the lower case letters
          ["B","B  2",0,[1,1,0,0,0,0]],
          ["C","C  3",0,[1,0,0,1,0,0]],
          ["D","D  4",0,[1,0,0,1,1,0]],
          ["E","E  5",0,[1,0,0,0,1,0]],
          ["F","F  6",0,[1,1,0,1,0,0]],
          ["G","G  7",0,[1,1,0,1,1,0]],
          ["H","H  8",0,[1,1,0,0,1,0]],
          ["I","I  9",0,[0,1,0,1,0,0]],
          ["J","J  0",0,[0,1,0,1,1,0]],
          ["K","K",   0,[1,0,1,0,0,0]],
          ["L","L",   0,[1,1,1,0,0,0]],
          ["M","M",   0,[1,0,1,1,0,0]],
          ["N","N",   0,[1,0,1,1,1,0]],
          ["O","O",   0,[1,0,1,0,1,0]],
          ["P",     "P",   0,[1,1,1,1,0,0]],
          ["Q",     "Q",   0,[1,1,1,1,1,0]],
          ["R",     "R",   0,[1,1,1,0,1,0]],
          ["S",     "S",   0,[0,1,1,1,0,0]],
          ["T",     "T",   0,[0,1,1,1,1,0]],
          ["U",     "U",   0,[1,0,1,0,0,1]],
          ["V",     "V",   0,[1,1,1,0,0,1]],
          ["W",     "W",   0,[0,1,0,1,1,1]],
          ["X",     "X",   0,[1,0,1,1,0,1]],
          ["Y",     "Y",   0,[1,0,1,1,1,1]],
          ["Z",     "Z",                 0,[1,0,1,0,1,1]],
          ["1",     "A  1",              3,[1,0,0,0,0,0]], // Then the numbers
          ["2",     "B  2",              3,[1,1,0,0,0,0]],
          ["3",     "C  3",              3,[1,0,0,1,0,0]],
          ["4",     "D  4",              3,[1,0,0,1,1,0]],
          ["5",     "E  5",              3,[1,0,0,0,1,0]],
          ["6",     "F  6",              3,[1,1,0,1,0,0]],
          ["7",     "G  7",              3,[1,1,0,1,1,0]],
          ["8",     "H  8",              3,[1,1,0,0,1,0]],
          ["9",     "I  9",              3,[0,1,0,1,0,0]],
          ["0",     "J  0",              3,[0,1,0,1,1,0]],
          [",",     ",",                 0,[0,1,0,0,0,0]],
          [";",     ";",                 0,[0,1,1,0,0,0]],
          [":",     ":",                 0,[0,1,0,0,1,0]],
          [".",     ".",                 0,[0,1,0,0,1,1]],
          ["!",     "!  +",              0,[0,1,1,0,1,0]],
          ["?",     str("?  ",chr(215)), 0,[0,1,1,0,0,1]],
          ["'",     "'  =",              0,[0,1,1,0,1,1]],
          ["#",     "#",                 0,[0,0,1,1,1,1]],
          ["+",     "!  +",              2,[0,1,1,0,1,0]],
          ["-",     "-",                 2,[0,0,1,0,0,1]],
          ["=",     "'  =",              2,[0,1,1,0,1,1]],
          [chr(215),str("?  ",chr(215)), 2,[0,1,1,0,0,1]], // multiplication
          [chr(247),chr(247),            2,[0,0,1,1,0,0]], // division
          [" ",     " ",                 0,[0,0,0,0,0,0]]];

// echo (  "charIDs", charIDs);   

/* 
I need to figure out how to create the charIDs string from brailleAlphabet so that it is guaranteed to be in sync
but for some reason brailleAlphabet is not recognized within the for loop
echo ( len(brailleAlphabet) );
charIDs = concat([for (c=[0:len(brailleAlphabet)]) brailleAlphabet[c][0]]);
charIDs = concat([brailleAlphabet[for (c=[0:len(brailleAlphabet)]) c][0]]);
  echo (brailleAlphabet);
    echo (  "charIDs", charIDs);   
*/       

brickXShift = 0;
brickYShift = 0;
numberHasStarted = false;

//
// A recursive module to create the brick(s) for the first character
// and then call itself, passing the calculated location and the rest of the characters
//
makeBricks (brickXShift, brickYShift, brick_letters, numberHasStarted);

module makeBricks (brickXShift, brickYShift, brick_letters, numberHasStarted) {
  
  // Search for the first character in the string passed to this module
  charIndex = search(brick_letters[0], charIDs)[0];
  //echo (brickXShift, brickYShift, brick_letters[0], charIndex, brick_letters, numberHasStarted); 
  
  // If the character is supported then process it 
  if (charIndex != undef) {
    // A special character: ^ (this is used to start a new line of bricks)
    if (charIndex == 0) { 
      if (len(brick_letters)>1)
        makeBricks (brickXShift+1, 0, substring(brick_letters, 1, len(brick_letters)), false);
    } else { 
    // Make a brick for a prefix cell, if any
    if (brailleAlphabet[charIndex][2] != 0 && (!numberHasStarted || (charIndex<53) || (charIndex>62))) {  
      translate ([brickXShift*brickXSpacing, brickYShift*brickYSpacing,0])
        brailleBrick (brickLength, brickWidth, brickHeight, braillePrefixes[brailleAlphabet[charIndex][2]][0], braillePrefixes[brailleAlphabet[charIndex][2]][1]);
    }
    // Make a brick for the character 
    translate ([brickXShift*brickXSpacing, (brickYShift+((brailleAlphabet[charIndex][2] == 0) ? 0 : 1) * ((!numberHasStarted || (charIndex<53) || (charIndex>62)) ? 1 : 0)) *brickYSpacing,0])
    brailleBrick (brickLength, brickWidth, brickHeight, brailleAlphabet[charIndex][0+text_mode], brailleAlphabet[charIndex][3]);
    // If there are more letters, call yourself to process the rest, passing the calculated location for the next cell 
    if (len(brick_letters)>1)
      makeBricks (brickXShift, brickYShift+1+(((brailleAlphabet[charIndex][2] == 0) ? 0 : 1) * (((charIndex<53)||(charIndex>62)) ? 1 : ((numberHasStarted == true) ? 0 : 1))), substring(brick_letters, 1, len(brick_letters)),
    ((charIndex>52)&&(charIndex<63)) ? true : false);
    }
    
  // Ignore any other character as being unsupported and if there are more letters, call yourself to process the rest
  } else {
    if (len(brick_letters)>1)
      makeBricks (brickXShift, brickYShift, substring(brick_letters, 1, len(brick_letters)), false);
  } 
}

/*
   Module to make a simple rectangular LEGO compatible brick
   Makes a #3001 4x2 brick by default
*/
module brailleBrick(length=4, width=2, height=1, brickText, studPattern) {

//echo (brickText, studPattern);
  // The brick
  color("BurlyWood") translate([PLAY/2+tolerance, PLAY/2+tolerance, 0])
    difference() {
      cube([length*UNIT_LENGTH-PLAY-2*tolerance, width*UNIT_LENGTH-PLAY-2*tolerance, height*PLATE_HEIGHT]);
      translate([WALL_THICKNESS-2*tolerance, WALL_THICKNESS-2*tolerance, -ROOF_THICKNESS])
        cube([length*UNIT_LENGTH-2*WALL_THICKNESS-PLAY+2*tolerance, width*UNIT_LENGTH-2*WALL_THICKNESS-PLAY+2*tolerance, height*PLATE_HEIGHT]);
    }

  // Smooth Braille pimples. A thin slice below each ellipsoid's equator is
  // embedded in the roof, leaving a rounded hemisphere above the surface.
  if(createStuds) {
    translate([0,0, height*PLATE_HEIGHT-0.00001])
      for (y = [0:1]) {
        for (x = [0:2]) {
          if (studPattern[x+3*y] == 1)
          color("Moccasin") translate([(x+0.5)*UNIT_LENGTH, (y+0.5)*UNIT_LENGTH, 0])
            braillePimple();
        }
      }
  }

  // The under-tubes (hollow cylinders)
  if (width > 1 && length > 1) {
    for (y = [1:width-1]) {
      for (x = [1:length-1]) {
        difference() {
		  translate([x*UNIT_LENGTH, y*UNIT_LENGTH, 0])
			cylinder(h=height*PLATE_HEIGHT-ROOF_THICKNESS+fudge, d = UNDERTUBE_OUTER_DIAMETER-2*tolerance);
		  translate([x*UNIT_LENGTH, y*UNIT_LENGTH, -fudge])
			cylinder(h=height*PLATE_HEIGHT-ROOF_THICKNESS+fudge, d = UNDERTUBE_INNER_DIAMETER+2*tolerance);				
		}
	  }
	}
  }

  // The under-studs (smaller solid cylinders) along the length
  if (width == 1 && length > 1 && createUnderStuds) {	
	for (x = [1:length-1]) {
	  translate([x*UNIT_LENGTH, 0.5*UNIT_LENGTH, 0])
	    cylinder(h=height*PLATE_HEIGHT-ROOF_THICKNESS+fudge, d=UNDERSTUD_DIAMETER-2*tolerance);
	}
  }

  // The under-studs (smaller solid cylinders) along the width
  if (length == 1 && width > 1 && createUnderStuds) {	
	for (y = [1:width-1]) {
	  translate([0.5*UNIT_LENGTH, y*UNIT_LENGTH, 0])
		cylinder(h=height*PLATE_HEIGHT-ROOF_THICKNESS+fudge, d=UNDERSTUD_DIAMETER-2*tolerance);
	}
  }
  
  // The Latin character is added in the area below the Braille dot pattern
  color("orange") translate([(brickLength-0.25)*UNIT_LENGTH, brickWidth/2*UNIT_LENGTH, height*PLATE_HEIGHT-0.00001]) rotate([0, 0, 90])
    linear_extrude(STUD_HEIGHT*0.5+fudge) text(brickText, font=fontName, size=textSize, halign="center", spacing=letterSpacing);

}

module braillePimple() {
  dotDiameter = BRAILLE_DOT_DIAMETER-2*tolerance;
  intersection() {
    scale([1, 1, BRAILLE_DOT_HEIGHT/(dotDiameter/2)])
      sphere(d=dotDiameter);
    translate([-dotDiameter/2, -dotDiameter/2, -fudge])
      cube([dotDiameter, dotDiameter, BRAILLE_DOT_HEIGHT+fudge]);
  }
}

function substring(string, start, end) =
  start < end ? str(string[start], substring(string, start + 1, end)) : "";

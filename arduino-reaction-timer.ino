const int greenLED = 7;
const int redLED = 6;
const int button = 2;

enum GameState {
  WAIT_START,
  WAIT_SIGNAL,
  WAIT_REACTION
};

GameState state = WAIT_START;

unsigned long signalTime = 0;
unsigned long reactionStart = 0;
unsigned long randomDelay = 0;

int buttonState = HIGH;
int lastReading = HIGH;

unsigned long lastDebounceTime = 0;

const unsigned long debounceDelay = 35;

void setup() {

  pinMode(greenLED, OUTPUT);
  pinMode(redLED, OUTPUT);

  pinMode(button, INPUT_PULLUP);

  Serial.begin(9600);

  digitalWrite(redLED, HIGH);
  digitalWrite(greenLED, LOW);

  randomSeed(analogRead(A0));

  Serial.println("STATUS,WAITING");

}

bool buttonPressed() {

  int reading = digitalRead(button);

  if (reading != lastReading) {

    lastDebounceTime = millis();
    lastReading = reading;

  }

  if (millis() - lastDebounceTime > debounceDelay) {

    if (reading != buttonState) {

      buttonState = reading;

      if (buttonState == LOW) {
        return true;
      }

    }

  }

  return false;

}

void loop() {

  bool pressed = buttonPressed();

  switch (state) {

    case WAIT_START:

      if (pressed) {

        digitalWrite(redLED, LOW);

        randomDelay = random(2000, 6000);

        signalTime = millis() + randomDelay;

        Serial.println("STATUS,GET_READY");

        state = WAIT_SIGNAL;

      }

      break;


    case WAIT_SIGNAL:

      if (pressed) {

        Serial.println("FALSE_START");

        Serial.println("STATUS,WAITING");

        digitalWrite(redLED, HIGH);

        state = WAIT_START;

      }

      else if (millis() >= signalTime) {

        digitalWrite(greenLED, HIGH);

        reactionStart = millis();

        Serial.println("STATUS,GO");

        state = WAIT_REACTION;

      }

      break;


    case WAIT_REACTION:

      if (pressed) {

        unsigned long reactionTime =
          millis() - reactionStart;

        digitalWrite(greenLED, LOW);

        digitalWrite(redLED, HIGH);

        Serial.print("RESULT,");

        Serial.println(reactionTime);

        Serial.println("STATUS,WAITING");

        state = WAIT_START;

      }

      break;

  }

}


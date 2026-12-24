[Watch This Video For a Demo!](https://drive.google.com/file/d/1C48pLlvG7S4YpenPFyqDJ4lUBrXjw7nP/view?usp=sharing)
# Arduino Reaction Time Tester

## Project Overview
The Arduino Reaction Time Tester is an interactive electronics project built using an Arduino Uno R3 and an Elegoo Super Starter Kit. The project measures how quickly a user reacts to a visual signal.

The system uses LEDs to indicate when the user should prepare and when they should press a button. Arduino measures the reaction time in milliseconds and sends the results to a computer, where a Processing application displays the data in a real-time dashboard.

## Objectives
- Build an interactive reaction-time measurement system.
- Learn how to interface LEDs and push buttons with an Arduino.
- Implement randomized timing and button-input detection.
- Measure reaction time using Arduino's `millis()` function.
- Establish serial communication between Arduino and Processing.
- Visualize collected data through a custom dashboard.

## Components Used

| Component | Quantity |
|---|---:|
| Arduino Uno R3 | 1 |
| Breadboard | 1 |
| Red LED | 1 |
| Green LED | 1 |
| Push Button | 1 |
| 220Ω Resistors | 2 |
| Jumper Wires | As needed |
| USB Cable | 1 |

## Wiring Configuration

| Component | Arduino Pin |
|---|---|
| Red LED Anode (+) | Digital Pin 6 through 220Ω resistor |
| Green LED Anode (+) | Digital Pin 7 through 220Ω resistor |
| Push Button | Digital Pin 2 |
| LED Cathodes (-) | GND |
| Other Push Button Connection | GND |

The push button uses Arduino's internal `INPUT_PULLUP` resistor, so an external pull-up resistor is not required.

## How It Works

1. **Start:** The user presses the push button to begin a reaction-time test.
2. **Waiting:** The red LED indicates that the system is waiting. Arduino generates a random delay between 2 and 6 seconds.
3. **Signal:** The green LED illuminates, indicating that the user should press the button.
4. **Measurement:** Arduino calculates the elapsed time between the green LED activating and the button being pressed.
5. **Results:** Arduino transmits the measured reaction time to the computer through serial communication.
6. **Dashboard:** Processing receives the data and updates the visual dashboard.

The system also detects premature button presses before the green LED activates and records them as false starts.

## Software Used

### Arduino IDE
The Arduino program controls the LEDs, detects button presses, generates randomized delays, measures reaction times, and transmits data through serial communication.

### Processing
The Processing application receives serial data from the Arduino and displays:

- Current game status.
- Most recent reaction time.
- Personal best reaction time.
- Average reaction time.
- Total number of attempts.
- False-start count.
- Graph of recent reaction times.

## Serial Communication

The Arduino communicates with Processing using a serial connection at **9600 baud**.

The data transmitted follows these formats:

| Message | Purpose |
|---|---|
| `STATUS,WAITING` | Waiting for the user to start |
| `STATUS,GET_READY` | Random delay is in progress |
| `STATUS,GO` | Green LED activated |
| `RESULT,<milliseconds>` | Sends measured reaction time |
| `FALSE_START` | Records a premature button press |

## Key Engineering Concepts

- Digital input and output
- Electronic circuit construction
- LED current limiting
- Internal pull-up resistors
- Button debouncing
- Randomized timing
- Reaction-time measurement
- Serial communication
- Real-time data visualization
- Basic data analysis

## Future Improvements

- Add multiple difficulty levels with different signal delays.
- Track and compare results across multiple users.
- Expand the dashboard with additional statistical analysis.
- Add a buzzer for an audible signal.
- Store reaction-time results for later analysis.
- Introduce multiple rounds and a final performance summary.

## Project Outcome

This project combines basic electronics, embedded programming, timing logic, and computer-based data visualization into one interactive system. It demonstrates how an Arduino can collect physical input, process measurements, and communicate results to a separate software application for analysis.


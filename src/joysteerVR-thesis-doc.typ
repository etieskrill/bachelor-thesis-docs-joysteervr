#set text(font: "Unit Rounded Pro")
#set page(margin: (top: 3cm, bottom: 2cm))

#v(35%)

#place(
  left,
  dx: -2.5cm,
  rect(width: 100% + 5cm, height: 8pt, fill: rgb("ffc000")),
)

#text(30pt)[
  #v(1.5em)
  joysteerVR
]

#text(16pt)[A Driving Simulator for Drive-by-Wire enabled Vehicles]

#v(1em)
Bachelor thesis

#v(1fr)

#grid(
  columns: 2,
  row-gutter: 1em,
  column-gutter: 35%,
  [Degree Programme:], [BSc Computer Science],
  [Author:], [Etienne Bratschi],
  [Thesis advisor:], [Marcus Hudritsch],
  [Expert:], [Harald Studer],
  [Date:], [#datetime.today().display("[day].[month].[year]")],
  v(5%), [],
  image("/assets/bfh_splash.jpg"), align(bottom, text(8pt, rgb("6d747e"))[School of Engineering and Computer Science]),
)

#pagebreak()

#set page(
  footer: context {
    box[
      #set text(8pt, rgb("697d94"))
      joysteerVR, 2.0, #datetime.today().display("[day].[month].[year]")
      #h(1fr)
      #set text(black)
      #counter(page).display("1")
    ]
  },
)

= Abstract

#pagebreak()
= Table of contents

#outline(depth: 3, title: none)

#set heading(numbering: "1.")

#pagebreak()
= Introduction

Bozzio AG @bozzio is a company located in Biel, who create drive-by-wire steering solutions for both private and industrial partners, which allow controlling a vehicle
via electronic means. These systems, called joysteer @joysteer, are designed to be installed on top of existing vehicles, without intrusive rebuilding of the cockpit or
surrounding systems.

Using a variety of Human Machine Interfaces (HMIs), these systems can for example be interacted with by people with physical disabilities using only their hands or feet.

#grid(
  columns: 3,
  [#figure(image("/assets/tilter.png"), caption: [Tilter HMI]) <tilter>],
  [#figure(image("/assets/microwheel.png"), caption: [Microwheel HMI]) <microwheel>],
  [#figure(image("/assets/4-way-joystick.png"), caption: [4-way Joystick HMI]) <4-way-joystick>],
)

Of the above HMIs, @tilter can be used for acceleration and braking, @microwheel for steering, and @4-way-joystick for both. There may be additional vehicle-dependent
controls for the horn, blinking etc.

However, driving a vehicle using such an HMI, where an input movement on the scale of millimeters can mean the difference between diving safely and crashing
into the guardrails at highway speeds is not easy, much less so than using the traditional pedals and steering wheel with much larger input travel, especially
when a single HMI controls both the gas/brake and steering input axes.

Given this context, one may want to familiarise themselves with the driving behaviour of a given HMI without the risk of damaging any physical equipment
in an accident. This is where joysteerVR, a driving simulator for virtual reality, comes in. It allows driving an accurately simulated vehicle in various conditions,
using the same HMIs as installed in an actual joysteer-equipped vehicle.

== Motivation

The joysteerVR simulator exists in a useable state already @bozic, having been ported from a Unity application, it now exists as a Godot application.
The original source code and repository are not publically available @joysteer-repo-github, but the repository has been officially moved to Bozzio since @joysteer-repo.
The core systems have been successfully ported from the Unity prototype, such as the car (not including exact simulated behaviour), certain driving environments,
and facilities to rout input from HMIs to the simulator wirelessly with little latency.

There are certain aspects that are to be improved, such as the accuracy of simulated driving behaviour, more complex driving environments, and various content additions,
such as more HMIs, the ability to use them, which will be the focus of this thesis.

#pagebreak()
= Current state

== Deployment modes

The application can be started in either desktop mode, in which any virtual reality (VR) components are disabled, or it can be deployed to a connected Meta Quest 3 VR headset.
Once the application is deployed to the headset, it must no longer be connected to the deploying computer.

== Driving environments

The implemented application supports multiple driving environments, henceforth called maps:
- a simplistic demo map, used for initial testing, and as the background for the main menu,
- a flat testing map, used for certain driving scenarios as well as for driving behaviour training, and
- a recreation of the TCS test track in Lignières.

There are a number of driving scenarios, which all use the flat testing map, and a set of traffic positioned according to the scenario. The traffic cones have are
collidable, and for each collision, a counter is incremented and displayed on the car's dashboard alongside the time taken as a form of grading metric for a driving performance.

== Vehicle

The driving behaviour of the simulated vehicle, specifically a VW T6, henceforth called the car, is implemented using Godot's Vehicle3D and related nodes and simulated
using Godot's default physics engine. The car has a set of parameters which influence simulation behaviour, listed here:
#table(
  columns: 2,
  table.header[*Parameter*][*Purpose*],
  [Engine Force], [Linear multiplier to the driving force applied by the hind wheels],
  [Brake Force], [Linear multiplier to the braking force applied by all wheels],
  [Idle Accel Force], [Linear multiplier to the driving force regardless of acceleration input (idling)],
  [Idle Brake Force], [Linear multiplier to the braking force regardless of braking input (engine braking)],
  [Target Speed Divisor], [Linear divisor to the target speed for a given set of inputs],
  [Idle Speed Limit], [The maximum speed reached on flat ground when idling in km/h],
  [Max Steer Angle], [The wheel steering angle when stering input is maximal],
)

The car has working rear mirrors, which accurately display what a reflection would look like using the player's point of view, rendered onto viewports placed on the mirrors.

Models for both the tilter (@tilter) and microwheel (@microwheel) HMIs are positioned in the virtual car, and move to the current real HMI input accordingly,
although a bug prevents the tilter from functioning properly.

== Training <previous_training>

There is a Godot scene used for training the parameters using an optimisation algorithm as described in @training, which must be started from the console using
the Godot engine command line tool, as the scene is not normally available. It allows reading recorded data from a single test drive in Lignières, which is preprogrammed into the scene.
For each training iteration, a new instance of the application is started, and the simulation runs in realtime.

The training error presented is equivalent to an average of \~1.7km/h over the training lap, and an average of \~175m of deviation over the recorded lap @bozic.

== Menus

There is a main menu, from which most scenes and scenarios can be accessed, as well as quitting the application. Inside each scene, there is a menu to restart the scene, or
return to the main menu. These work only when the simulator is run in desktop mode, and not in VR at the time of writing.

== Performance

The application consistently stays well above the performance outline of 60 frames per second in all scenes and scenarios, with only minimal delay between loading new scenes.

#pagebreak()
= Requirements

This section defines who the stakeholders are, and what requirements have been identified in conjunction with the stakeholders.

== Stakeholder

The primary stakeholder is Bozzio AG. They intend to use the simulator to train drivers new to the joysteer system, potentially even as the first point of contact.
Thus, the final application must be launchable and operable by a non-technical user with ease, which includes the setup complication of a virtual reality headest.

== Requirements <requirements>

The following functional requirements are present for the scope of this thesis:

#table(
  columns: 2,
  table.header[*Requirement*][*Description*],
  [Improve simulation],
  [Improve the simulated car's behaviour to more closely match the recorded track data via training],

  [Increase simulation capabilities],
  [Evaluate whether the current simulation setup can support the level of physical accuracy desired, and add capabilities if possible],

  [Integrate other HMIs],
  [Two out of eight HMIs are available at the time of writing @joysteer, the rest are to be added as well],

  [HMI hotswapping],
  [With the addition of other HMIs, the ability to change HMI configuration at runtime becomes desireable],

  [Certification map],
  [Driving certification scenarios are to be added as a starting point for drivers and to make driving performances measurable, this requires a map to place the scenarios on],

  [VR Menu Interactibility #footnote[This may habe been a bug, or due to updates in Godot, but the menus were not interactible in VR by any means]],
  [Menus must be made interactible with in VR],
)

== Non-funcional requirements

The following non-functional requirements are present for the scope of this thesis:

#table(
  columns: 2,
  table.header[*Requirement*][*Description*],
  [Performance budget], [The application must run on at least 60 frames per second at all times],
  [Scene/scenario loading],
  [When switching scenes or scenarios, the loading process must not take a significant amount of time],

  [Intuitive UI],
  [Menus and how to access them must be intuitive and self-explanatory, and a control scheme must be provided],

  [User comfort],
  [During operation, the application must not explicitly create uncomfortable situations for the user (e.g. sudden movements out of the control of the user), and reduce effects such as nausea.],
)

#pagebreak()
== Objectives

=== Simulation improvement

The primary objective is improving the driving simulation over the metrics that were achieved previously in @previous_training. This will be done using more track data collected on different tracks and with various driving styles to gather a more diverse dataset. The underlying training method will not change, but the architecture will change drastically over what is currently implemented to increase simulation speed.

=== Analyse simulation capabilies

Based on results from training, we may be able to deduce shortcomings of the current simulation framework, and identify means to both increase the accuracy on current scenarios, and increase the variety of scenarios it can accurately simulate. These do not necessarily have to be implemented, but clearly documenting them for future reference is valuable.

=== HMI Integration

At least the five most used HMIs (the tilter in @tilter, microwheel in @microwheel, 4-way-joystick in @4-way-joystick, microwheel with force-feedback, and 2-way joystick) are to be present
both in the input adapter so they can provide input to the simulator, and as animated models in the virtual car to increase immersion, and show what HMIs are connected and working
in a diegetic way.

=== HMI Hotswapping

While the simulator is running, one should be able to remove one or more currently connected HMIs and add one or more new HMIs to the physical configuration in a plug-and-play fashion,
and the input adapter should automatically detect this, take input from whatever HMIs are available, and send information on connected HMIs to the simulator so it can display the
correct models.

=== Certification map

Just like in a regular driving exam, joysteer drivers must complete a set of driving scenarios, such as highway driving, roundabouts, parking etc. These provide a perfect starting point
for trainee drivers, on top of allowing them to specifically train for these scenarios. This has the added benefit of creating closed, controlled environments, where a driving performance
may be scored depending on different characteristics, such as swerving from the driving lane, being within the speed limit, and completion time.

These scenarios were also a requirement for the previous thesis @bozic, but due to time constraints, a relatively rudimentary system using a flat map and traffic cones was implemented for certain scenarios. These shall be replaced by a map containing at least the streets required for the scenarios, and a mechanism to move to and start scenarios within the map.

=== VR Menu interactibility

As mentioned in @requirements, the fact that menus are not interactible in VR may have been a bug. Whatever the cause, this must be fixed, and minimally, the menus must be navigable using
the joysticks and buttons on the Meta Quest 3 controllers, and optimally, use a pointer system, in which one may point toward a button, and click it directly.

=== Performance

60 frames per second with minimal to no stuttering are an absolute requirement for user experience, especially in VR. This is an everlasting goal, as every change introduced will have an impact on performance, and must be continually monitored. This also includes loading times between scenes and/or scenarios, which should never take longer than 10 seconds for map loading, and 1 second for in-map scenario changes.

=== UI Usability

Controls must adhere to the control scheme that would be expected as a reasonable default. When controls deviate from expected behaviour or are platform specific, these must be explained in
a manual. Menus must be placed in reasonable and visible locations, have simple layouts, and only have elements whose functions are self-describing based on their name or label.

=== User comfort

User comfort must be ensured to the best of ability. This includes rules for VR, such as: no sudden movements which are not user controlled, and techniques to reduce e.g. nausea, such as
screen-space vigniettes when moving quickly, or a fade-to-black for scene/scenario transitions.

#pagebreak()
= Implementation

This section includes hard- and software requirements, technical descriptions of components, and how to deploy the various systems of the simulator and training cycle.

== Hardware stack (merge with components?)

#table(
  columns: 3,
  table.header[*Name*][*Purpose*][*Notes*],
  [Meta Quest 2/3], [Run simulator application], [],
  [Windows/Linux computer], [Forward input from HMIs to simulator], [Needs to have PCAN-View installed],
  [Gas/Brake HMI], [Provide bas/brake input], [Can be a tilter, 4-way joystick, or slider],
  [Steer HMI],
  [Provide steering input],
  [Can be a microwheel #footnote[Including versions with and without force feedback], 4-way joystick, or 2-way joystick],
)

== Software stack <software_stack>

Developed and tested on Windows.

#table(
  columns: 3,
  table.header[*Name*][*Purpose*][*Version*],
  [Godot], [Building the simulator], [4.6.x],
  //TODO godot plugins
  [Python], [Running the car trainer], [3.12.x],
  //TODO python libs
)

== Runtime stack

== Components

This section details what application components exist for what purpose, and how they interact with each other.

=== Maps
==== Certification map
==== Training map
=== Car <car>
==== Input

packet structure is detailed in @hmi_adapter_packets.

=== HMI Adapter

The python script for the adapter can be found at `BozzioHmiInput/HMIDetection.py`.

Since the HMIs communicate via a CAN bus using the CANopen protocol, this first needs to be translated into a format the simulator can understand.
Using the `canopen` library for Python, the CAN bus is accessed using a PCAN-to-USB adapter, which allows directly reading values from the bus.

Depending on the type of HMI being read from, the gas, brake, and steer values are extracted. The object ids are the same for every HMI, only the node id is different.
Each of these fall in the integer range [0,30000], and are normalised to the float range [0,1].

The adapter will continually scan for changes in the network by polling all node ids corresponding to known HMIs once every second.
Each HMI may be capable of providing gas/brake input, steer input, or both, which is defined in the dictionaries at the top of the script.
Each poll cycle, the adapter chooses the first gas/brake device and first steer device that is physically available based on their order in the dictionaries
in order to read input from them. This means that HMIs can be hotswapped during operation seamlessly.

==== Packet structure <hmi_adapter_packets>

In regular operation, the adapter and simulator communicate over a UDP socket, with packet contents being UTF-8 encoded JSON.
This is done to minimise latency and avoid the size overhead introduced by e.g. HTTP, especially for small packets.
Packets are simply broadcast over the local network, on both the adapter as well as the simulator side, so it is recommended to use a private network for communication.
The adapter listens on port `9998`, and the simulator on `9999`.

There are two types of packets being sent between these peers:

1. a state packet containing the current gas, brake and steer states, which is sent every 0.01 seconds, and looks like this:
  ```JSON
  {
    "type": "state",
    "steerAngle": <steer_angle>,
    "gasAngle": <gas_angle>,
    "brakeAngle": <brake_angle>
  }
  ```
2. and a hardware change packet when HMI configuration changes, which is sent every second, and looks like this:
  ```JSON
  {
    "type": "hardwareChange",
    "steerDevice": <steer_node_id>,
    "gasBrakeDevice": <gas_brake_node_id>
  }
  ```
  where node ids are CANopen node ids.

#pagebreak()
== Deployment

=== Simulator

#figure(table()) <build_templates>

=== HMI Adapter

//TODO replace with bib reference?
Follow the instructions in the root README under `Installing and running the simulator > Input adapter` for installation.

The adapter will continually print a troubleshooting hint if the PCAN driver is not available or the PCAN adapter not plugged in.
It also prints a notification if no HMI configuration that can provide both gas/brake and steer input could be found.

#pagebreak()
== Training <training>

The car's parameters (detailed in @car) are trained (optimised) to most accurately match the driving behaviour of a real VW T6
via algorithmic means. To this end, a set of test scenarios were driven on various tracks in the VW T6 provided by Bozzio.
The data recorded during these drives is used to train the parameters using an optimisation algorithm.

=== Training data source

During a test drive, the gas, brake, and steer state, as well as the position and velocity of the vehicle, are recorded continuously via two separate
components. The data produced by these components is merged together, and produce the simulator input, as well as the recorded trajectory for comparison.

==== CAN Sniffer

The sniffer script can be found at `BozzioHmiInput/CanSniffer.py`.

This script, using the same technology as the HMI adapter, reads the gas, brake, and steer states from the CAN bus.
Additionally, vehicle velocity is available, and also recorded.
This has the advantage of reduced latency and is independent of GNSS tracking inaccuracy when compared to the other source of velocity detailed in @racebox.

The recorded data is written to a CSV file located at `TrackData/Raw/CANSniffer/<recording_start_unix_timestamp>/values.csv`,
in the format `Timestamp,Brake,Gas,Steer,Speed`, where
- `Timestamp` is the unix epoch timestamp in milliseconds,
- `Brake`, `Gas` and `Steer` are the unnormalised sensor values in the range [0,30000]
- `Speed` is the vehicle speed in km/h

Note that these properties are not polled, like in the HMI adapter, but instead, CANopen service objects are published by joysteer
at a rate of \~50Hz and listened to by a sniffer, as actively polling the objects could interfere with the joysteer system.

==== RaceBox <racebox>

In order to record the vehicle's position, a "RaceBox Micro" by #link("https://www.racebox.pro/products/racebox-micro")[RaceBox] was used.
It is capable of recording position and speed via GNSS as well as linear and rotational acceleration at a rate of 25Hz.

Recorded track data must be downloaded from #link("https://www.racebox.pro")[RaceBox's website] in the standard CSV format, and desposited into
`TrackData/Raw/RaceBox`.

=== Training scenarios

In order to normalise data for training, a training scenario must be defined in `TrackData/Scenarios/scenarios.csv`.
A scenario must have name unique to the `Name` column, and a start and end timestamp, which are UTC timestamps from the RaceBox track files.

When training is started, the preparation script at `TrackData/prepare_scenarios.py` will automatically search through all available recorded data
in order to create a simulation input file at `TrackData/<scenario_name>.csv`, and the corresponding real trajectory at `TrackData/Real/<scenario_name>.csv`
for each scenario.
Data must be available from both the CAN Sniffer and RaceBox components with a tolerance of 50 milliseconds, marginally longer than the recording
frequency of 25Hz (40 milliseconds) of the RaceBox, the slowest datasource. Values from the sniffer are interpolated to the nearest value in RaceBox data.

A scenario must start with the vehicle being stationary, and should include a period of at least one second with no input, as when the simulated vehicle
is spawned, it may rock up and down while the simulated suspension adjusts, during which power may not be correctly transmitted from the wheels to the ground.

The preparation script will fail fast if these preconditions, among some others, are not met.

The list of scenarios used for training at the time of writing is:
#table(
  columns: 2,
  table.header[*Scenario name*][*Description*],
  [lignieres-slow-1], [A long, complex track driven at low speeds to represent regular driving],
  [lignieres-fast-1], [A long, complex track driven at higher speeds to represent more erratic driving],
  [vauffelin-accel-brake-1],
  [A straight line acceleration to around 110km/h with following full brake to represent isolated engine and brake strength],

  [vauffelin-circles-1],
  [A continuous series of circles driven at various speeds to represent consistent cornering behaviour],
)

=== Car training adapter

The car in @car has a child node `Trainer`, which is responsible for switching the simulator into training mode and simulating input when the `--simulate` flag
is passed to the application. In trainer mode, this node also requires the `--scenario-path <path_to_scenarios_directory>` flag to be set.

The primary function of this node is to load all scenarios in the scenario path, disable the `InputHandler`, which usually receives HMI input,
and override its input values with the recorded ones for each loaded scenario in succession. This effectively replays the recorded HMI inputs to the simulated car,
and causes it to drive a certain trajectory depending on the car's parameters.
During a simulated drive, the relative position in meters and velocity in km/h are written to `<scenarios_path>/Simulated/<scenario_name>.csv` at \~60Hz.

One run of all scenarios is called an iteration. Before an iteration can start, the trainer node must receive a parameter packet as defined in @trainer_packets.
The car's parameters are updated to the received parameters at the beginning of an iteration.
Between each iteration, the vehicle is reset to the coordinate origin, and has its linear and angular velocity set to zero.
At the end of an iteration, the trainer node sends an iteration packet as defined in @trainer_packets to the Python trainer.

==== Increasing simulation speed <sim_speed_opt>

Without any changes the the aforementioned process, training is unreasonably slow. An iteration played back in realtime with only the four currently defined scenarios
would take about six minutes to complete, and with several hundreds of iterations being the minimum for a meaningful training session, a full training cycle may well
take time in excess of a day.

There are two optimisations that can be made.

Increasing the simulation speed to the point where hardware resource usage becomes the bottleneck is the simple one. This includes the following code in Godot:
```GDScript
  Engine.time_scale = TIMESCALE
  Engine.physics_ticks_per_second = int(TIMESCALE * 60)
  Engine.max_physics_steps_per_frame = int(TIMESCALE * 8)
```
Where `TIMESCALE` is set to 1000 by default. In addition to this, we can run Godot in headless mode, meaning the rendering frontend will be completely disabled
and the need to load and render any expensive resources eliminated.

//TODO show reliability proof and max error from realtime to 1000x
//TODO talk about performance issue if not solved

The second optimisation is already implemented by the way parameters are now passed.
Training used to function by loading a specific scene made only for training, and passing car parameters via command line arguments.
Each iteration would require a new instance of the simulator to be started, and this would bring the associated overhead of having to load and initialise the engine
and load all resources anew. The new architecture starts one instance, and passes parameters and results while it is running, saving time on said loading overhead.

//TODO write sim speed increase conclusion when performance issue solved or confirmed not solvable

=== Python trainer

Parameter optimisation happens in a python script located at `TrackData/train.py`.

The trainer is responsible for creating a simulator instance, passing parameters to it, calculating an error for the optimisation algorithm based on the returned
simulated trajectories, and of course the optimisation algorithm itself.

The algorithm is a metaheuristic evolutionary algorithm called _differential evolution_ (DE). It uses a population of candidate solutions, which it tries to iteratively
improve by combining members of the population, and keeping those with the lowest error scores. It is capable of searching large, noisy, potentially discontinuous
candidate spaces, and most importantly does not rely on gradients, and thus does not require the problem to be differentiable.
This is important as while the simulator's underlying physics implementation is technically open-sourced and available, it is infeasable to calculate the gradient
for a system as complex as the simulator, and it is handled as a black box anyway.

//TODO bib ref? https://docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.differential_evolution.html
The trainer uses an implementation provided in the `scikit-learn` library for python.

On startup, the trainer creates an instance of the simulator in headless mode as discussed in @sim_speed_opt, and loads all of the recorded scenario trajectories.
It then sends a parameter packet to the simulator, as defined in @trainer_packets, and will wait for the simulator to respond with an iteration packet
as defined in @trainer_packets.

When training is done, the best set of parameters is printed to the console. //TODO should probably save them to a file

=== Communication <trainer_packets>

As throughput is not as critical as with the input adapter, but correct transmission is, a TCP socket is used so send packets between trainer and simulator.
The socket uses the port `10000`.

Two types of packets are sent:

1. a parameter packet containing the parameters to be used in the next iteration by the simulator:
  ```JSON
  {
    "type": "params",
    "engineForce": <engine_force_param>,
    "brakeForce": <brake_force_param>,
    "idleAccelForce": <idle_acceleration_force_param>,
    "idleBrakeForce": <idle_brake_force_param>,
    "targetSpeedDivisor": <target_speed_divisor_param>,
    "idleSpeedLimit": <idle_speed_limit_param>,
    "maxSteerAngle": <max_steer_angle_param>
  }
  ```
2. and an iteration packet for the simulator to notify the trainer of a completed iteration:
  ```JSON
  {
    "type": "iteration"
  }
  ```

=== Parameter optimisation

The following bounds were chosen for each parameter:
#table(
  columns: 3,
  table.header[*Parameter*][*Lower bound*][*Upper bound*],
  [Engine Force], [4000], [7000],
  [Brake Force], [10], [25],
  [Idle Accel Force], [0], [0.8],
  [Idle Brake Force], [0], [0.5],
  [Target Speed Divisor], [20], [400],
  [Idle Speed Limit], [5], [18],
  [Max Steer Angle], [0.25], [1.25],
)

When an iteration is done, the trainer reads the simulated scenario trajectories, merges them with the recorded trajectories at the nearest available timestamp
with a tolerance of 0.1 seconds, and calculates the mean squared error (MSE) at each merged point for the velocity directly, and for the position using the
euclidian distance.

The errors are combined in a weighted sum, where the weight of the velocity error is controlled by the constant `ALPHA` (10 by default), and the position error uses
`BETA` (1 by default) as its weight. These weights were chosen to assign velocity roughly one quarter of the total error, and position three quarters.
The combined error is then passed to the DE algorithm, which returns the set of parameters for the next iteration.

The number of iterations for DE are set by the `MAX_ITERATIONS` constant (9 by default) and population size is controlled by the `POPULATION_SIZE` constant (8 by default).

During the training for the results presented in @results, all of the mentioned default configuration values were used.

=== Deployment

In order to deploy a simulator training session, the development requirements described in @software_stack must be available.
Ensure build templates for Godot are installed, or follow @build_templates if not.

First, the simulator application must be exported, which can be done under `Project > Export...` in the top left corner.
#figure(image("/assets/export_sim.png", width: 50%), caption: [The export button])

In the popup window, make sure to select the `Windows Desktop (Runnable)` preset, and press the `Export Project` button at the bottom.
#figure(image("/assets/export_sim_preset.png", width: 80%), caption: [Choosing the correct export preset and exporting])

The trainer will use the exported pre-built application, so if any changes were made to the application, it must be exported again prior to training.

Python virtual environment with dependencies from `TrackData/requirements.txt` installed must be activated in the current session.

Now the trainer script at `TrackData/train.py` can be run from the root of the repository.

#pagebreak()
== Performance optimisation
=== Analysis with Meta Quest Performance Analyzer
wow we ain't makin it
=== Analysis with Godot Performance/Visual Monitor
equally as useless as mqpa
=== Analysis with RenderDoc/Nsight?
=== Measures
car opt and stuff

#pagebreak()
= Results <results>

training mainly


//TODO adjust if sim speed bug is fixed
On a system with an AMD Ryzen 7 5800X CPU, 32GB of DDR4 RAM, and an NVIDIA RTX 4070 graphics card, a full training session with default parameters takes around an hour.

#pagebreak()
= Discussion

training anomalies, causes, remedies

#pagebreak()
= Conclusion

how sim is probably inadequate, how tech is probably inadequate for performance

#pagebreak()
= Future steps

all the todoium

#pagebreak()
= List of illustrations

#outline(
  title: none,
  target: figure.where(kind: image),
)

#pagebreak()
= Contents of the table

#outline(
  title: none,
  target: figure.where(kind: table),
)

#pagebreak()
= Glossary

do at all?

#pagebreak()
= Bibliography

#bibliography("bibliography.yml", title: none)

#pagebreak()
= Appendix

do i really have to post most of the source code here?

#pagebreak()
= Declaration of originality for student work

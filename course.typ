// ===========================================================================
// The course, as data. Everything the site renders comes from this file.
// Fields hold content (`[...]`), not strings, wherever markup belongs.
// No html.elem here — keeping this file target-agnostic is what lets
// `typst eval` read it in paged mode for .ics/PrairieLearn/etc.
// ===========================================================================

#let intro = [
  Welcome to CSE11! This quarter we will explore programming in Java in an
  object-oriented style, with a focus on representing, specifying, testing, and
  breaking down open-ended computational problems.
]
#let term = (
  course: "CSE 11",
  name: "Fall 2026",
  title: "Introduction to Programming and Computational Problem-Solving",
  start: datetime(year: 2026, month: 9, day: 28),   // Monday of week 1
  weeks: 10,
  weeks-descending: false,   // reverse-chronological; flip for forward order
  // Build-time "now". datetime.today() makes the current-week highlight
  // follow the clock, at the cost of a non-reproducible build; pin a date
  // here to make it deterministic (tests do this). It is only as fresh as the
  // last build, which is why the deploy workflow also runs daily.
  //
  // offset: -8 is San Diego time (PST; during PDT the day turns over at 1am
  // instead of midnight). CI runs in UTC, and without it an evening build
  // would already be tomorrow -- Sunday night would highlight the next week.
  today: datetime.today(offset: -8)
)

#let doodle = none   // path to an image, or none

#let quick-links = (
  (label: [🏠 Course Home], href: "index.html"),
  (label: [✅ Syllabus], href: "syllabus.html"),
  (label: [📋 Assignments], href: "assignments.html"),
  (label: [🙋 Piazza], href: "https://piazza.com/class/mu7d4ro26uc7dl"),
  (label: [🗓️ Course Calendar], href: "calendar.html"),
  (label: [📥 Gradescope], href: "https://www.gradescope.com/courses/1404864"),
  (label: [🖥️ PrairieLearn], href: "https://us.prairielearn.com/pl/course_instance/232999"),
)

#let staff = (
  (name: "Ben Ochoa", role: [Instructor], href: "https://cseweb.ucsd.edu/~bochoa/", hours: [Office Hours: Wed 8:00 PM-9:00 PM (primary) and Mon 8:00 PM-9:00 PM (secondary), CSE 3234]),
  (name: "Joe Politz", role: [Instructor], href: "https://jpolitz.github.io", hours: [Office Hours: Tue 11am-12pm, Galbraith Hall 253 and Wed 9-10:00am, CSE 3109]),
  (name: "Anya Bouzida", role: [TA], href: none, email: "abouzida@ucsd.edu", hours: []),
  (name: "Daniela Perry", role: [TA], href: none, email: "dsperry@ucsd.edu", hours: []),
  (name: "Gonzalo Allen-Perez", role: [TA], href: none, email: "gallenperez@ucsd.edu", hours: []),
  (name: "Neel Shitolay", role: [TA], href: none, email: "nshitolay@ucsd.edu", hours: []),
  (name: "Rachel Lim", role: [TA], href: none, email: "ral077@ucsd.edu", hours: []),
  (name: "Sydney Zhang", role: [TA], href: none, email: "syz001@ucsd.edu", hours: []),
  (name: "Amanda Tsai", role: [Tutor], href: none, email: "a7tsai@ucsd.edu", hours: []),
  (name: "Blake Newhouse", role: [Tutor], href: none, email: "blnewhouse@ucsd.edu", hours: []),
  (name: "Brendan Barber", role: [Tutor], href: none, email: "btbarber@ucsd.edu", hours: []),
  (name: "Gavin Wu", role: [Tutor], href: none, email: "gawu@ucsd.edu", hours: []),
  (name: "Kathy Charry", role: [Tutor], href: none, email: "kacharry@ucsd.edu", hours: []),
  (name: "Marta Krylova", role: [Tutor], href: none, email: "mkrylova@ucsd.edu", hours: []),
  (name: "Tianlin Situ", role: [Tutor], href: none, email: "tsitu@ucsd.edu", hours: []),
  (name: "Zach Swanson", role: [Tutor], href: none, email: "zswanson@ucsd.edu", hours: []),
)

// --------------------------------------------------------------- the calendar
// One flat array. `kind` picks the lozenge and the lane; `due`-kind items
// render in the right-hand lane of their week.

#let d(m, day) = datetime(year: 2026, month: m, day: day)


/*
┌─────────┬──────┬──────────────────────────────────────────────────┬─────────────────────────────────────────────────────────────┐
│  field  │ req? │                       type                       │                           effect                            │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ date    │ yes  │ datetime (use the d(month, day) helper)          │ picks the week and the row                                  │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ kind    │ yes  │ string                                           │ lozenge color + which lane                                  │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ title   │ yes  │ content [...]                                    │ the main text                                               │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ n       │ no   │ int                                              │ appended to the label: Lecture 1. Omit → bare Lecture       │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ who     │ no   │ content or string, default none                  │ dimmed lozenge, after the kind lozenge                      │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ href    │ no   │ string, default none                             │ makes the title a link                                      │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ extras  │ no   │ array of (label: content, href: str), default () │ small parenthesized links after the title — (slides) (code) │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ reading │ no   │ content, default none                            │ inline, muted, prefixed ·                                   │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ note    │ no   │ content, default none                            │ muted line below the entry                                  │
├─────────┼──────┼──────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────┤
│ time    │ no   │ string, default none                             │ appended to the lozenge: Due 9:30am                         │
└─────────┴──────┴──────────────────────────────────────────────────┴─────────────────────────────────────────────────────────────┘
*/

#let sessions = (
  (date: d(9, 24), kind: "lecture", n: 0, who: "Joe", title: [Programs and values], href: none,
   extras: (
     (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/definitions-and-values.pdf"),
     (label: [notes], href: "https://drive.google.com/file/d/1itvjKiYiGCoDTVxVXDfq7mp-Qk5Eq9qI/view?usp=sharing"),
   )),

  (date: d(9, 28), kind: "lecture", n: 1, who: "Ben", title: [Programs and values], href: none,
   extras: (
     (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/definitions-and-values.pdf"),
     (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec1.pdf"),
   )
  ),
  (date: d(9, 29), kind: "lecture", n: 2, who: "Joe", title: [Records and methods], href: none,
   extras: (
     (label: [composition worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/composition-styles.pdf"),
     (label: [notes], href: "https://drive.google.com/file/d/1ZOz16PhBrfCj6O0hWGoPeYShPn69Um5K/view?usp=sharing"),
   )),
  (date: d(9, 30), kind: "lecture", n: 2, who: "Ben", title: [Records and methods], href: none,
   extras: (
     (label: [composition worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/composition-styles.pdf"),
     (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec2.pdf"),
   )),
  (date: d(10, 1),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/programs-and-values/programs-and-values.html", title: [Ch01,02,03], time: "9:30am"),
  (date: d(10, 1), kind: "lecture", n: 3, who: "Joe", title: [Designing Data], href: none,
    extras: (
      (label: [names worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/student-names.pdf"),
      (label: [notes], href: "https://drive.google.com/file/d/16eZ86aJ0-a0uxS4EdFqFsjdHP04h7aCG/view?usp=sharing"),
    )
  ),
  (date: d(10, 2), kind: "due", time: "11:59pm", title: [PA0], href: "assignments/pa0.html"),
  (date: d(10, 3), kind: "disc", n: 1, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week1.pdf"),
    )
  ),

  // Week 2
  (date: d(10, 5), kind: "lecture", n: 3, who: "Ben", title: [Designing Data], href: none,
    extras: (
      (label: [names worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/student-names.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec3.pdf"),
    ),
  ),
  // Past-due readings link to the book: the PrairieLearn assessment is hidden
  // once its deadline passes, and the chapter itself stays readable.
  (date: d(10, 6),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/recipe-for-success/breaking-it-down.html", title: [Ch04], time: "9:30am"),
  (date: d(10, 6),  kind: "lecture", n: 4, who: "Joe", title: [`java` and main], href: none,
    extras: (
      (label: [main worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/main-and-java.pdf"),
      (label: [demo code], href: "https://github.com/ucsd-cse11/fa26-lecture-4-joe"),
      (label: [notes], href: "https://drive.google.com/file/d/10XEVPMAT4mJ92YLxrsVKbDp0WFw6t4Vl/view?usp=sharing"),
    ),
  ),
  (date: d(10, 7),  kind: "lecture", n: 4, who: "Ben", title: [`java` and main], href:none,
    extras: (
      (label: [main worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/main-and-java.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec4.pdf"),
    ),
  ),
  (date: d(10, 8),  kind: "lecture", n: 5, who: "Joe", title: [Arrays], href:none,
    extras: (
      (label: [accumulators worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/accumulators.pdf"),
    )),
  (date: d(10, 8),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/arrays/collections.html", title: [Ch05], time: "9:30am"),
  (date: d(10, 9), kind: "due", time: "11:59pm", title: [PA1], href: "assignments/pa1.html"),
  (date: d(10, 10), kind: "disc", n: 2, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week2.pdf"),
    )
  ),

  // Week 3
  (date: d(10, 12),  kind: "lecture", n: 5, who: "Ben", title: [Arrays], href:none,
    extras: (
      (label: [accumulators worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/accumulators.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec5.pdf"),
    )),
  (date: d(10, 13),  kind: "lecture", n: 6, who: "Joe", title: [Memory in Java], href:none,
    extras: (
      (label: [memory diagrams worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/memory-diagrams.pdf"),
    )),
  (date: d(10, 13),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/memory/where-things-are.html", title: [Ch06], time: "9:30am"),
  (date: d(10, 14),  kind: "lecture", n: 6, who: "Ben", title: [Memory in Java], href:none,
    extras: (
      (label: [memory diagrams worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/memory-diagrams.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec6.pdf"),
    )),
  (date: d(10, 15),  kind: "lecture", n: 7, who: "Joe", title: [Nesting Objects], href:none,
    extras: (
      (label: [days and pixels worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/days-and-pixels.pdf"),
    )),
  (date: d(10, 15),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/nested-and-2d/2d-arrays.html", title: [Ch07], time: "9:30am"),
  (date: d(10, 17), kind: "disc", n: 3, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week3.pdf"),
    )
  ),

  // Week 4
  (date: d(10, 19),  kind: "lecture", n: 7, who: "Ben", title: [Nesting Objects], href:none,
    extras: (
      (label: [days and pixels worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/days-and-pixels.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec7.pdf"),
    )),
  (date: d(10, 20),  kind: "lecture", n: 8, who: "Joe", title: [Interfaces], href:none,
    extras: (
      (label: [regions worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/regions.pdf"),
      (label: [notes], href: "assets/lecture-8-notes.pdf"),
    )),
  (date: d(10, 20),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/sharing-behavior/searching-for-images.html", title: [Ch08], time: "9:30am"),
  (date: d(10, 21),  kind: "lecture", n: 8, who: "Ben", title: [Interfaces], href:none,
    extras: (
      (label: [regions worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/regions.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec8.pdf"),
    )),
  (date: d(10, 22),  kind: "lecture", n: 9, who: "Joe", title: [Recursive Data], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/region-calls.pdf"),
      (label: [notes], href: "assets/lecture-9-notes.pdf"),
    )),
  (date: d(10, 22),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Ch09], time: "9:30am"),
  (date: d(10, 23), kind: "due", time: "11:59pm", title: [PA2], href: "assignments/pa2.html"),
  (date: d(10, 24), kind: "disc", n: 4, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week4.pdf"),
    )
  ),

  // Week 5
  (date: d(10, 26),  kind: "lecture", n: 9, who: "Ben", title: [Recursive Data], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/region-calls.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec9.pdf"),
    )),
  (date: d(10, 27),  kind: "lecture", n: 10, who: "Joe", title: [Java Details], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/reading-pict-2.pdf"),
      (label: [notes], href: "assets/lecture-10-notes.pdf"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture10"),
    )),
  (date: d(10, 27),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Ch10], time: "9:30am"),
  (date: d(10, 27), kind: "due", time: "Nov 6 11:59pm", title: [PA3], href: "assignments/pa3.html"),
  (date: d(10, 28),  kind: "lecture", n: 10, who: "Ben", title: [Java Details], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/reading-pict-2.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec10.pdf"),
    )),
  (date: d(10, 29),  kind: "lecture", n: 11, who: "Joe", title: [Extending Classes], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/drawing-picts.pdf"),
      (label: [notes], href: "assets/lecture-11-notes.pdf"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture11"),
    )),
  (date: d(10, 29),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Ch11], time: "9:30am"),
  (date: d(10, 30), kind: "due", time: "11:59pm", title: [PA1Re], href: "https://us.prairielearn.com/pl/course_instance/232999/assessments"),
  (date: d(10, 31), kind: "disc", n: 5, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week5.pdf"),
    )
  ),

  // Week 6
  (date: d(11, 2),  kind: "lecture", n: 11, who: "Ben", title: [Extending Classes], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/drawing-picts.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec11.pdf"),
    )),
  (date: d(11, 3),  kind: "lecture", n: 12, who: "Joe", title: [Abstract Classes and Mutation], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/design-choices.pdf"),
      (label: [notes], href: "assets/lecture-12-notes.pdf"),
    )),
  (date: d(11, 3),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Ch12], time: "9:30am"),
  (date: d(11, 4),  kind: "lecture", n: 12, who: "Ben", title: [Abstract Classes and Mutation], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/design-choices.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec12.pdf"),
    )),
  (date: d(11, 5),  kind: "lecture", n: 13, who: "Joe", title: [Designing a Simulation], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba.pdf"),
      (label: [notes], href: "assets/lecture-13-notes.pdf"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture13"),
    )),
  (date: d(11, 5),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Ch13], time: "9:30am"),
  (date: d(11, 7), kind: "disc", n: 6, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week6.pdf"),
    )
  ),

  // Week 7
  (date: d(11, 9),  kind: "lecture", n: 13, who: "Ben", title: [Designing a Simulation], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec13.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec13.zip"),
    )),
  (date: d(11, 10),  kind: "lecture", n: 14, who: "Joe", title: [Implementing a Design], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba-code.pdf"),
      (label: [notes], href: "assets/lecture-14-notes.pdf"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture14"),
    )),
  (date: d(11, 11), kind: "holiday", title: [University Holiday: No lecture and discussion], href: none),
  (date: d(11, 12),  kind: "lecture", n: 15, who: "Joe", title: [Collections], href:none),
  (date: d(11, 12),  kind: "due", href: "https://us.prairielearn.com/pl/course_instance/232999/assessments", title: [Readings catch-up (Ch1–13)], time: "9:30am"),
  (date: d(11, 14), kind: "disc", n: 7, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week7.pdf"),
    )
  ),
  
  // Week 8
  (date: d(11, 16),  kind: "lecture", n: 14, who: "Ben", title: [Implementing a Design], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba-code-ben.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec14.zip"),
    )),
  (date: d(11, 17),  kind: "lecture", n: 16, who: "Joe", title: [Strategy Interfaces], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba-strategy.pdf"),
      (label: [notes], href: "assets/lecture-16-notes.pdf"),
      (label: [blog post], href: "https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/#property-tests-constraints-that-cant-break"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture16"),
    )),
  (date: d(11, 18),  kind: "lecture", n: 15, who: "Ben", title: [Strategy Interfaces], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/roomba-strategy-ben.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec15.zip"),
    )),
  (date: d(11, 19),  kind: "lecture", n: 17, who: "Joe", title: [Files and Exceptions], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/file-walk.pdf"),
      (label: [notes], href: "assets/lecture-17-notes.pdf"),
      (label: [code], href: "https://github.com/ucsd-cse11/lecture17"),
    )),
  (date: d(11, 19),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/dramatis-personai/asking-ai.html", title: [Ch14], time: "9:30am"),
  (date: d(11, 24),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/files-and-throw/files-intro.html", title: [Ch15], time: "9:30am"),
  (date: d(12, 1),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/more-patterns/early-return.html", title: [Ch16], time: "9:30am"),
  (date: d(12, 4),  kind: "due", href: "https://ucsd-cse11.github.io/book/fa26/review/values-records-methods.html", title: [Review], time: "11:59pm"),
  (date: d(11, 13), kind: "due", time: "11:59pm", title: [PA2Re], href: "https://us.prairielearn.com/pl/course_instance/232999/assessments"),
  (date: d(12, 4), kind: "due", time: "11:59pm", title: [PA3Re], href: "https://us.prairielearn.com/pl/course_instance/232999/assessments"),
  (date: d(12, 9), kind: "due", time: "11:59pm", title: [PA4Re], href: "https://us.prairielearn.com/pl/course_instance/232999/assessments"),
  (date: d(11, 21), kind: "disc", n: 8, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week8.pdf"),
    )
  ),

  // Week 9
  (date: d(11, 23),  kind: "lecture", n: 16, who: "Ben", title: [Files and Exceptions], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/file-walk.pdf"),
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec16.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec16.zip"),
    )
  ),
  (date: d(11, 24),  kind: "lecture", n: 18, who: "Joe", title: [Extending the Drive], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/extending-the-drive.pdf"),
      (label: [notes], href: "assets/lecture-18-notes.pdf"),
    )),
  (date: d(11, 25),  kind: "lecture", n: 17, who: "Ben", title: [Extending the Drive], href:none,
    extras: (
      (label: [worksheet], href: "https://ucsd-cse11.github.io/book/fa26/worksheets/extending-the-drive.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec17.zip"),
    )),
  (date: d(11, 28), kind: "disc", n: 9, title: [], href: none,
    extras: (
      (label: [slides], href: "assets/discussions/discussion_week9.pdf"),
    )
  ),

  // Week 10
  (date: d(11, 30),  kind: "lecture", n: 18, who: "Ben", title: [Classes, for the Record], href:none,
    extras: (
      (label: [slides], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec18.pdf"),
      (label: [code], href: "https://cseweb.ucsd.edu/classes/fa26/cse11-002/lec18.zip"),
    )
  ),
  (date: d(12, 1),  kind: "lecture", n: 19, who: "Joe", title: [Classes, for the Record], href:none,
    extras: (
      (label: [notes], href: "assets/lecture-19-notes.pdf"),
    )),
  (date: d(12, 2),  kind: "lecture", n: 19, who: "Ben", title: [Ask Me Anything], href:none,
  ),
  (date: d(12, 3),  kind: "lecture", n: 20, who: "Joe", title: [Ask Me Anything], href:none,
    extras: (
      (label: [notes], href: "https://docs.google.com/presentation/d/1UFOuhK4kmb6DIxuo07QiDklXrLA1xiEo1237IoPRm8U/edit?usp=sharing"),
      (label: [rmlive], href: "https://github.com/jpolitz/rmlive"),
    )),
)

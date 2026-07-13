import { useState } from "react";

const initialTasks = [ {
  name: "Water the plants",
  details: "There are two plants on the patio, and one plant in the kitchen. They need to be watered about once a week.",
}, {
  name: "Reply to invoices",
  details: "No details.",
}, {
  name: "Book dentist appointment",
  details: "Dr. Davis, 555-189-1022.",
} ]

function App() {
  const [tasks] = useState(initialTasks);

  return (
    <main>
      <h1>Tasks</h1>
      <ul>
        {tasks.map((task) => (
          <li key={task.name}>{task.name}</li>
        ))}
      </ul>
    </main>
  );
}

export default App;

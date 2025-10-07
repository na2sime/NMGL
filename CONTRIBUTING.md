# Contributing to NMGL

First off, thank you for considering contributing to NMGL! It's people like you that make NMGL such a great tool for the gaming community.

## 🎯 How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the issue list as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

* **Use a clear and descriptive title**
* **Describe the exact steps to reproduce the problem**
* **Provide specific examples**
* **Describe the behavior you observed and what behavior you expected**
* **Include screenshots if relevant**
* **Include your environment** (OS, browser, versions)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

* **Use a clear and descriptive title**
* **Provide a detailed description of the suggested enhancement**
* **Explain why this enhancement would be useful**
* **List any similar features in other projects if applicable**

### Pull Requests

* Fill in the pull request template
* Follow the coding style used throughout the project
* Include tests when adding new features
* Update documentation as needed
* End all files with a newline

## 🚀 Development Process

### Setup Development Environment

1. **Fork and clone the repository**
```bash
git clone https://github.com/YOUR_USERNAME/NMGL.git
cd NMGL
```

2. **Install dependencies**

```bash
# Rust backend
cd backend-rust
cargo build

# Python backend
cd ../backend-python
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Frontend
cd ../frontend
npm install
```

3. **Setup environment variables**
```bash
# Copy example env files
cp backend-rust/.env.example backend-rust/.env
cp backend-python/.env.example backend-python/.env
```

4. **Run the development servers**
```bash
# Terminal 1: Rust API
cd backend-rust
cargo run

# Terminal 2: Python ML API
cd backend-python
python -m app.main

# Terminal 3: Frontend
cd frontend
npm run dev
```

### Development Workflow

1. Create a new branch: `git checkout -b feature/my-new-feature`
2. Make your changes and commit: `git commit -am 'Add some feature'`
3. Push to the branch: `git push origin feature/my-new-feature`
4. Submit a pull request

### Coding Standards

#### Rust
* Follow Rust standard style (`cargo fmt`)
* Run clippy and fix warnings (`cargo clippy`)
* Add tests for new functionality
* Keep functions small and focused

#### Python
* Follow PEP 8 style guide
* Use type hints
* Add docstrings for functions and classes
* Run tests with `pytest`

#### TypeScript/React
* Use TypeScript strict mode
* Follow functional component patterns
* Use meaningful variable and function names
* Add JSDoc comments for complex functions

### Testing

* Write unit tests for new features
* Ensure all tests pass before submitting PR
* Aim for high code coverage

```bash
# Rust tests
cd backend-rust
cargo test

# Python tests
cd backend-python
pytest

# Frontend tests
cd frontend
npm test
```

### Commit Messages

* Use the present tense ("Add feature" not "Added feature")
* Use the imperative mood ("Move cursor to..." not "Moves cursor to...")
* Limit the first line to 72 characters or less
* Reference issues and pull requests liberally after the first line

Examples:
```
Add video thumbnail generation
Fix authentication token expiration bug
Update README with Docker instructions
```

## 📊 Contributing Clips and Verifications

### Uploading Clips

* Only upload gameplay clips from CS:GO or Valorant
* Ensure clips are under 100MB and under 2 minutes
* Provide accurate metadata (game, map, weapon, etc.)
* Be honest about suspected cheat behavior
* Do not upload copyrighted or inappropriate content

### Verifying Clips

* Watch the entire clip before voting
* Vote based on observable behavior, not speculation
* Provide constructive comments when unsure
* Maintain respectful communication
* Report inappropriate content

## 🤝 Code of Conduct

### Our Pledge

We pledge to make participation in our project a harassment-free experience for everyone, regardless of age, body size, disability, ethnicity, gender identity and expression, level of experience, nationality, personal appearance, race, religion, or sexual identity and orientation.

### Our Standards

**Positive behavior includes:**
* Using welcoming and inclusive language
* Being respectful of differing viewpoints
* Gracefully accepting constructive criticism
* Focusing on what is best for the community

**Unacceptable behavior includes:**
* Trolling, insulting/derogatory comments, and personal attacks
* Public or private harassment
* Publishing others' private information without permission
* Other conduct which could reasonably be considered inappropriate

### Enforcement

Instances of abusive, harassing, or otherwise unacceptable behavior may be reported to the project team. All complaints will be reviewed and investigated promptly and fairly.

## 📜 License

By contributing to NMGL, you agree that your contributions will be licensed under the MIT License.

## ❓ Questions?

Feel free to open an issue with your question or reach out to the maintainers directly.

Thank you for contributing to NMGL! 🎮

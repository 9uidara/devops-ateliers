package tn.esprit.spring.control;

import java.util.List;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.esprit.spring.entities.User;
import tn.esprit.spring.services.IUserService;

// userRestControl
@RestController // = @Controller + @ResponseBody
@RequestMapping("/user")
public class UserRestControl {

	private final IUserService userService;

	// Chap4 Q30 : injection par constructeur au lieu de @Autowired sur le champ
	public UserRestControl(IUserService userService) {
		this.userService = userService;
	}

	// URL : http://localhost:8082/timesheet-devops/user/retrieve-all-users
	@GetMapping("/retrieve-all-users")
	public List<User> retrieveAllUsers() {
		return userService.retrieveAllUsers();
	}

	// http://localhost:8082/timesheet-devops/user/retrieve-user/{user-id}
	@GetMapping("/retrieve-user/{user-id}")
	public User retrieveUser(@PathVariable("user-id") String userId) {
		return userService.retrieveUser(userId);
	}

	// Ajouter User : http://localhost:8082/timesheet-devops/user/add-user
	@PostMapping("/add-user")
	public User addUser(@RequestBody User u) {
		return userService.addUser(u);
	}

	// Supprimer User : http://localhost:8082/timesheet-devops/user/remove-user/{user-id}
	@DeleteMapping("/remove-user/{user-id}")
	public void removeUser(@PathVariable("user-id") String userId) {
		userService.deleteUser(userId);
	}

	// Modifier User : http://localhost:8082/timesheet-devops/user/modify-user
	@PutMapping("/modify-user")
	public User updateUser(@RequestBody User user) {
		return userService.updateUser(user);
	}

}

package tn.esprit.spring.services;

import java.util.List;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.springframework.stereotype.Service;

import tn.esprit.spring.entities.User;
import tn.esprit.spring.repository.UserRepository;

@Service
public class UserServiceImpl implements IUserService {

	private static final Logger l = LogManager.getLogger(UserServiceImpl.class);

	private final UserRepository userRepository;

	// Chap4 Q30 : injection par constructeur au lieu de @Autowired sur le champ
	public UserServiceImpl(UserRepository userRepository) {
		this.userRepository = userRepository;
	}

	@Override
	public List<User> retrieveAllUsers() {
		// Chap4 Q30 : ne plus renvoyer null
		return userRepository.findAll();
	}

	@Override
	public User addUser(User u) {
		User utilisateur = null;
		try {
			l.info("In addUser()");
			utilisateur = userRepository.save(u);
			l.info("Out of addUser()");
		} catch (Exception e) {
			l.error("error in addUser() : {}", e.getMessage());
		}
		return utilisateur;
	}

	@Override
	public User updateUser(User u) {
		// Chap4 Q30 : variable locale inutilisée "u_saved" supprimée
		User userUpdated = null;
		try {
			l.info("In updateUser()");
			userUpdated = userRepository.save(u);
			l.info("Out of updateUser()");
		} catch (Exception e) {
			l.error("error in updateUser() : {}", e.getMessage());
		}
		return userUpdated;
	}

	@Override
	public void deleteUser(String id) {
		try {
			l.info("In deleteUser()");
			userRepository.deleteById(Long.parseLong(id));
			l.info("Out of deleteUser()");
		} catch (Exception e) {
			l.error("error in deleteUser() : {}", e.getMessage());
		}
	}

	@Override
	public User retrieveUser(String id) {
		User u = null;
		try {
			u = userRepository.findById(Long.parseLong(id)).orElse(null);
		} catch (Exception e) {
			l.error("error in retrieveUser() : {}", e.getMessage());
		}
		return u;
	}

}
